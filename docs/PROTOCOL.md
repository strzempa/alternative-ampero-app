# Ampero Mini USB MIDI protocol (draft)

Source: static analysis of the official Ampero Editor **1.6.0** (macOS, arm64 slice) and 1.3.3
(x86_64), for interoperability. Nothing here has been confirmed against a real pedal yet.
Confidence: ✅ certain (constant in the code) · 🟡 likely · ❓ hypothesis.

## 1. Transport ✅

- **CoreMIDI only** (class-compliant USB MIDI); no HID, no vendor driver.
- The editor picks the MIDI port whose name contains one of: `Ampero`, `MP100`, `MP80`,
  `Ampero one`, `HOTONE MP100 PRODUCT`, `HOTONE MP80 PRODUCT`, `Ampero Mini`.
- Messages are **SysEx**; JUCE adds `F0` / `F7`.
- Internally the Ampero Mini is **MP50** (`algorithm_50.xml`, `description50.xml`,
  `update_firmware_mp50`, `GeneralSettingContent_MP50`).

## 2. Frame ✅

```
F0 | 21 25 7F | 4D 50 2D tt | cc | i3 i2 i1 i0 | data... | F7
     header     "M  P  -  ?"  cmd   id (32-bit BE)  payload
```

| bytes | meaning |
|---|---|
| `21 25 7F` | fixed Hotone header (`7F` 🟡 = "all devices") |
| `4D 50 2D tt` | model tag "MP-x", `tt` ∈ {`32` '2', `50` 'P', `64` 'd'} |
| `cc` | `11` = request/read 🟡, `12` = set/write 🟡 |
| `i3..i0` | 32-bit command/parameter ID, big-endian. In `0x11` frames `i3` is always `00` |
| `data` | `0x12` only: raw payload bytes, zero-padded to the requested length (1–17 bytes seen) |

No checksum in the send path. IDs are chosen so every byte is < 0x80 (`0x00020609` → `00 02 06 09`).
How values > 127 are encoded is ❓ (capture needed).

Model tag by the editor's internal device type (v1.6.0) ✅: 0, 2 → `MP-d`; 1 → `MP-P`; 4 → `MP-2`;
other → bare frame starting with `11`. Which one is the Ampero Mini is ❓ (P2): the first capture
answers it, the tag is in every frame. Version 1.3.3 numbered the types differently but used the
same tags.

## 3. Read requests (`0x11`)

| ID | where the editor sends it | meaning |
|---|---|---|
| `0x0500` | `MainComponent::deviceConnected` | 🟡 identify / handshake |
| `0x0501` | firmware-update windows, "info" | 🟡 device / firmware info |
| `0x2060D` | `manageSignalChain` | ✅ read the module order (see §8) |

## 4. Write requests (`0x12`): 102 call sites

**Global settings** (one UI class, mostly length 1): `0x0001–0x0009`, `0x0200–0x020E`,
`0x0400–0x040B`; length 4: `0x0100/0103/0106/0109`, `0x0300/0303/0306/0309`, `0x20200`, `0x20300`,
`0x20400`. 🟡 The `0x01xx`/`0x03xx` groups (step 3, length 4) look like Global EQ bands.

**CTRL/EXP and assignments**: `0x10000`, `0x20000`, `0x2001x`, `0x2002x`, `0x201xx`,
`0x2060x–0x2061x`, `0x3A`, `0x4C`.

| ID | len | context |
|---|---|---|
| `0x20020` | 2 | 🟡 BPM / tempo |
| `0x20624` | 2 | EXP2 settings |
| `0x20127` / `0x20128` | 1 / 3 | model-specific settings |
| `0x20607` | 2 | module view (AMP/FX1) |
| *(computed)* `base + 0x100` | 1 | 🟡 **effect parameter change**; base probably from module, algorithm and knob `ID` |

## 5. Preset and IR transfer 🟡

Debug strings in the editor: preset sent as **header → data → tail**, each chunk **acknowledged** by
the pedal; presets read per package (`RequstPresetPerPackage`); a separate path for IR data.

## 6. ⚠️ Deny list

Never send, enforced by `SafetyGuard` in `core/`:

- `0x0502` (length 0, inside the firmware-update procedure);
- anything from the firmware-update or IR-upload paths until their format is understood.

`0x0501` appears in update code too: allowed only after it is seen in a normal-connection capture.

## 7. Verification plan

0. `dart run bin/ampero_probe.dart` (docs/MIDI_HELPER.md): read-only handshake with each model tag; may settle P2 before any sniffing.
1. MIDI Monitor with "Spy on output to destinations", then launch the editor → model tag, handshake, replies.
   Full scenario: docs/CAPTURE_SESSION.md; analysis: `tools/sysex_log.py`; whole day: docs/PEDAL_DAY.md.
2. One effect knob 0→1→2→…→max → parameter ID and value encoding.
3. Block on/off, change algorithm, change preset, change BPM.
4. Save a preset → header/data/tail/ACK sequence.
5. Replay **only** whitelisted `0x11` through `ampero-midi`, then single `0x12` parameter writes (`--allow-writes`) to a scratch preset.

## 8. Confirmed on the pedal (Ampero Mini, firmware 2.2, 2026-11-29)

First contact with `ampero_probe` (read-only):

```
-> F0 21 25 7F 4D 50 2D tt 11 00 00 05 00 F7                  handshake read, tt = '2', 'P' or 'd'
<- F0 21 25 7F 4D 50 2D 32 12 00 00 05 00 01 05 F7            reply, always tag '2'
-> F0 21 25 7F 4D 50 2D 32 11 00 02 06 0D F7                  read signal chain
<- F0 21 25 7F 4D 50 2D 32 12 00 02 06 0D 00 01 02 03 04 05 06 07 08 F7
```

- **P2 settled: the Mini is "MP-2".** It answers requests sent with any tag, and always replies with `'2'`.
  We send `'2'` (the codec default).
- **Replies use command `0x12`** with the same ID as the request, followed by the data: the frame layout
  of §2 holds in both directions, with no checksum.
- **Handshake reply data: `01 05`.** Meaning unknown (a protocol or model version?); recorded as is.
- **0x2060D returns the module order**: 9 bytes, one module index per position. `00 01 ... 08` is the
  default order FX1 FX2 AMP NR CAB EQ FX3 DLY RVB. Since firmware 1.2 the modules can be dragged into
  another order (release notes), so the chain is **not fixed**; moving a module in the official editor
  during the capture session will show how a new order is written.
- No unsolicited messages in the first second after opening the port.

## 9. Editor start-up, decoded (capture 2026-11-29, firmware 2.2)

MIDI Monitor spying on Ampero Editor 1.6.0 while it connects (2 856 SysEx frames). Replies to every
read are `0x12` frames with the same ID. The editor sends its first handshake with tag `d`, then `2`.

| ID | direction | count | what it is |
|---|---|---|---|
| `0x500` / `0x501` | read → reply | 1 | handshake (`01 05`) / device info |
| `0x20900` | read → reply | 1 | global settings? (202 bytes) |
| `0x20500` | read (index 0–10) → reply | 11 | 11 slots, 69 bytes each, empty = `0F…`: Sound Clone list? |
| `0x20700` | read (index 0–19) → reply | 20 | 20 slots: user IRs / names? |
| `0x20C00` → `0x20D00` | pedal → ack | 198 | per-preset summary (6 bytes) for 198 presets |
| `0x20E00` → `0x20F00` | pedal → ack | 990 | **every preset, 5 chunks each** (99 factory + 99 user) |
| `0x20A00` → `0x21200`…`0x21600` | ask → header, 5 chunks, end | 1 | the open preset (§12) |
| `0x2060D` | read → reply | 1 | module order |

**Value encoding (P3, first half settled):** payload bytes are sent as **nibbles, high first**
(`0x2E` → `02 0E`), which keeps every byte < 0x80. A preset chunk is 4 raw header bytes
(bank 0 = factory / 1 = user, preset 0–98, 0, chunk 0–4) followed by nibbles. Joined, a preset is
460 bytes:

| offset | meaning |
|---|---|
| 3 | patch volume (46 in the test preset) |
| 4–19 | name, ASCII, zero-padded (16 characters) |
| 95 + 33·k | module k (FX1 … RVB): **on/off** (1 byte), algorithm code = `base_index + child_index`, 15 parameters in catalog order. Every number is **14-bit, two 7-bit bytes, high first** (as in live edits), raw scale: Recaller Time 450 ms = `03 2E` = 430 + 20; CAB Hi Cut Off = `0E 09` = 1801. All 1791 blocks of the start-up capture match exactly one catalog entry; on/off matches the editor's LEDs (confirmed on User P07-1, 2026-11-29) |
| 395 | patch tempo (120) |
| 410–427 | module order, 16-bit each (`0 1 … 8`) |

Open points for the capture session: what `b0` is (FX1 had 1, the rest 0: on/off or category?),
how `child_index` is disambiguated (it is unique only together with `base_index`), why some
parameters do not line up with the catalog order (Tube Eko: 10, 3100, 56 for Mix/Feedback/Time;
cabinet Low/High Cut), and how a single parameter change is written. Preset changes from the editor
are plain MIDI: Bank Select (CC 0) + Program Change. `tools/preset_dump.py` decodes the presets of a
capture.

## 10. Live editing, decoded (captures 2026-11-29, firmware 2.2) — P3 settled

Everything the editor sends while editing is fire-and-forget: the pedal does not reply.

| what | message | example |
|---|---|---|
| **set algorithm** | SysEx `12`, ID `10 MM 00 01`, data `[code hi] [code lo]` | FX2 → Green Drive: `… 12 10 02 00 01 00 00 F7` |
| **set parameter** | SysEx `12`, ID `10 MM 00 02`, data `[code hi] [code lo] [param] [value hi] [value lo]` | DLY Tube Eko Time = 3980: `… 12 10 08 00 02 00 05 02 1F 0C F7` |
| **module on/off** | Control Change, channel 1, CC `47 + module`: FX1 48, FX2 49, AMP 50, NR 51, CAB 52, EQ 53, FX3 54, DLY 55, RVB 56; 127 = on, 0 = off ✅ all nine | FX1 on: `B0 30 7F` |
| **change preset** | Bank Select (CC 0) + Program Change, channel 1 | — |

- `MM` = module number, 1-based in the default order: FX1 1, FX2 2, AMP 3, NR 4, CAB 5, EQ 6, FX3 7,
  DLY 8, RVB 9 (seen: 1, 2, 3, 8).
- **algorithm code = `base_index + child_index`** from the catalog, unique within each module
  (checked for all 9). Pitch Shift = 128 + 16 = 144 → `01 10`; Tube Eko = 5 → `00 05`.
- **values are 14-bit, two 7-bit bytes, high first, raw scale**: `1F 0C` = 31·128 + 12 = 3980 (Time
  maximum, i.e. 4000 ms); AMP Volume 0…100 → `00 00` … `00 64`.
- `param` = parameter index in the catalog's order, 0-based (Tube Eko: Mix 0, Feedback 1, Time 2).
- Clicking a block in the editor re-sends "set algorithm" with the current one.
- On/off CC 48–56 confirmed for all nine modules (capture 2026-11-29 19:57).
- The preset dump's module block (§9) is therefore `[code hi] [code lo] [?] [15 × param, 16-bit LE]`;
  why Tube Eko's dumped values are not in the catalog order is still open.

## 11. Presets, names and patch settings (captures 2026-11-29 19:59-20:04) ✅

| what | message | example |
|---|---|---|
| **change preset** | Bank Select (CC 0) = 0 factory / 1 user, then Program Change = `(bank − 1) × 3 + slot − 1` | User P07-2: CC 0 = 1, PC 19 |
| **rename** | SysEx 12, ID `10 00 00 00`, data `[bank] [program]` + name as plain ASCII, 16 bytes zero-padded | `… 12 10 00 00 00 01 12 54 45 53 54 00 … F7` = "TEST" in User P07-1 |
| **save** | SysEx 12, ID `00 02 06 07`, data `[bank] [program]`, followed by the rename frame with the name | `… 12 00 02 06 07 01 12 F7` |
| **patch volume** | CC 7, 0–100 | |
| **patch tempo** | CC 73 = high 7 bits, CC 74 = low 7 bits (BPM) | 200 BPM: CC 73 = 1, CC 74 = 72 |
| **Pre / Post** | CC 8: 1 = Pre, 0 = Post | |

- MIDI Monitor shows program numbers from 1; the byte sent is 0-based (P01-1 = 0). The editor's own
  frames confirm it: User P07-1 is `01 12` (18).
- Clicking the Factory / User tab also selects the same number in the other set.
- The editor's Rename sends the name, then save (`0x20607`), then the name again: renaming saves.
- No replies from the pedal to any of these.

## 12. Reading presets, and the module order (captures 2026-11-29) ✅

**Stored preset:** read `0x20800` with data `[bank] [program]`, one request per preset (the editor
asks for 00 00 … 00 62, then 01 00 … 01 62). The pedal answers:

1. `0x20C00` header, 6 bytes (`[bank] [program] 07 18 01 40`) → ack write `0x20D00 [bank] [program] 01`
2. five `0x20E00` chunks `[bank] [program] 00 [part]` + nibbles → each acked with
   `0x20F00 [bank] [program] 00 [part] 01`
3. `0x21000 [bank] [program] 00 05` = done.

**Open (edited) preset:** read `0x20A00 [00 00]`; the same dance with `0x21200` / `0x21300`,
`0x21400` / `0x21500`, `0x21600`; the header starts `01 00` whatever preset is open, so the slot has
to be known from the last Program Change.

**Module order:** read `0x2060D` → 9 module indices (0 = FX1). Write: SysEx 12, ID `00 02 06 0D`
with the 9 indices in chain order, e.g. `00 01 03 04 05 06 07 02 08` puts AMP after FX3.

**Layout fix (2026-11-29):** the module blocks start at 95, not 96, and use 14-bit big-endian numbers;
the first byte of each block is on/off. The earlier reading (16-bit little-endian from 96) only
looked right for values under 128.

Implemented in `core/lib/src/protocol/messages.dart` (encoders, `PresetBlob`) and
`core/lib/src/device/live_device.dart` (`MidiAmperoDevice`), guarded by `SafetyGuard.liveEditing()`
in Dart and `OutgoingGuard` in the helper (CC/PC on channel 1, only CC 0, 7, 8, 48–56, 73, 74).

**Confirmed end to end (2026-11-29, User P07-1):** reading the open preset matches the editor
value for value; module on/off (CC), a parameter (DLY Time 600), an algorithm change (FX2 → Green
Drive, the pedal loads the model defaults) and save (`0x20607` + name) all work; the saved preset
comes back after switching to P07-2 and back.
