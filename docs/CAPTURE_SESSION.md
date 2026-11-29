# Capture session: recording the official editor

Goal: settle P2 (model tag) and P3 (parameter IDs and value encoding) in **one** session, by
recording what Ampero Editor sends while you make changes with known values.

Run `ampero_probe` first (docs/MIDI_HELPER.md). If it already gets answers, this session still
gives us the parameter encoding (P3), which the probe cannot.

## Rules

- **Five seconds of doing nothing between steps.** The parser splits steps on silence, so the
  gaps are our markers. If you make a mistake, wait five seconds and redo the step; note it.
- Write down what you actually did, one line per step, in `steps.txt` (copy
  `docs/capture/steps-template.txt` and fix values that came out different).
- Work in the **scratch preset** (see docs/PEDAL_DAY.md). Never click a firmware update; if the
  editor offers one, decline. (`sysex_log.py` flags 0x502 if it ever shows up.)
- Prefer typing exact values when the editor allows it (double-click / text field); otherwise
  drag and write down the value the editor displays.

## Setup

1. Ampero Mini on USB, Ampero Editor **closed**.
2. MIDI Monitor: Sources → tick **Spy on output to destinations** and the Ampero source; in the
   filter keep SysEx on. Clear the window.
3. Start a stopwatch or just count: the gaps matter, not exact times.

## Steps

| # | action | what it tells us |
|---|---|---|
| 0 | Launch Ampero Editor, let it connect and load everything, touch nothing | handshake, model tag, device info, full preset read |
| 1 | Select the scratch preset in the editor | preset change |
| 2 | AMP: choose **Rector Dual M** | algorithm select, block IDs |
| 3 | AMP Gain: 0, then 1, then 2 (pause 1 s between, not 5) | parameter ID, smallest steps |
| 4 | AMP Gain: 50, then 100 | range end |
| 5 | DLY: choose **Analog Eko**; Time: 20, 127, 128, 500, 4000 | values above 127: the encoding question |
| 6 | EQ: choose **Para EQ**; Gain 1: -12, 0, +12 | negative values |
| 7 | AMP: choose **Voxy 30HW TB**; Char: Cool, then Hot | menus |
| 8 | FX1 off, then on | block on/off |
| 9 | BPM: 120, 121, 60 | tempo (0x20020?) |
| 10 | Rename the preset to `TEST1234` | names |
| 11 | Save to the scratch slot | save sequence, ACK |
| 12 | On the **pedal**: switch to the next preset and back with the footswitches | pedal → editor messages |
| 13 | On the **pedal**: turn a knob on the device | pedal → editor parameter messages |
| 14 | Quit Ampero Editor | disconnect |
| 13b | *(before 14)* Drag one module (e.g. DLY before AMP) to another place in the chain, then back | how the module order (0x2060D) is written |
| 15 | *(optional)* Reopen, load one IR into **User IR 3** (unused slot), quit | file upload; useful later, skip if unsure |

## Save and analyse

MIDI Monitor: Edit → Select All, Edit → Copy, paste into `capture.txt` (also File → Save, keep the
`.mmon`). Then:

```sh
python3 tools/sysex_log.py capture.txt --steps steps.txt --json capture.json
```

It prints the tag(s) seen, every ID with how often it went each way, the frames of each step,
and for steps with several writes to one ID which bytes change and which encodings give a
monotonic series. Send `capture.txt`, `steps.txt` and the output; they contain no personal data
(preset names aside).
