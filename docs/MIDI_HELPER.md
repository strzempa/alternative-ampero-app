# ampero-midi: the CoreMIDI helper

Dart has no MIDI of its own, so the server talks to the pedal through a small Swift program,
`helper/ampero-midi`, started as a child process. They speak JSON lines over stdin/stdout:
the helper knows CoreMIDI and nothing about presets; the Dart core knows the protocol and
nothing about CoreMIDI. The same helper will serve the Flutter desktop app later.

```
ampero_mcp / ampero_probe (Dart)  --stdin-->  ampero-midi (Swift)  --USB MIDI-->  Ampero Mini
        SafetyGuard                <--stdout--    OutgoingGuard     <--SysEx-----
```

## Build and test (macOS 11+, Xcode or Command Line Tools)

```sh
cd helper/ampero-midi
swift build -c release        # -> .build/release/ampero-midi
swift test                    # hex, guard and SysEx reassembly; needs Xcode for XCTest
```

Try it by hand, with the pedal connected and the official editor **closed**:

```sh
printf '{"op":"list"}\n{"op":"open","name":"Ampero"}\n' | .build/release/ampero-midi
```

Or start `.build/release/ampero-midi` and type the requests after it says it is ready. Do not paste
the command and the requests together: the shell would queue the requests as shell commands.

## First contact: `ampero_probe`

```sh
cd core
dart run bin/ampero_probe.dart            # finds the helper in ../helper/ampero-midi/.build/release
```

Read-only. It lists the MIDI ports, opens the Ampero, sends the handshake read (0x500) with each
candidate model tag (`2`, `P`, `d`: open question P2) and, if one answers, reads the signal chain
(0x2060D). Everything received is printed and saved to `probe-<time>.json` and `.log`. If nothing
comes back, fall back to recording the official editor with MIDI Monitor (docs/PROTOCOL.md §7).

## Protocol (stdin/stdout)

| request | reply |
|---|---|
| `{"op":"list"}` | `{"op":"list","ok":true,"sources":[...],"destinations":[...]}` |
| `{"op":"open","name":"Ampero"}` | `{"op":"open","ok":true,"source":"...","destination":"..."}` (name: case-insensitive substring) |
| `{"op":"send","hex":"F0 ... F7"}` | `{"op":"send","ok":true}` |
| `{"op":"close"}` | `{"op":"close","ok":true}` |

Every request gets exactly one reply, in order; failures are `{"op":...,"ok":false,"error":"..."}`.
Events can arrive at any time: `{"event":"sysex","hex":"F0 ... F7","t":<ms>}` and
`{"event":"setup_changed"}`. EOF on stdin ends the helper.

Flags: `--allow-writes` (off by default: write frames, command 0x12, are refused) and `--log FILE`
(every frame in and out, tab-separated: ms, direction, hex).

## Safety, twice

1. **Dart `SafetyGuard`** decides what may be sent: no firmware-update IDs, reads only from an allow
   list, no writes until their format is confirmed.
2. **Swift `OutgoingGuard`** refuses anything that is not an Ampero editor frame, any firmware-update
   ID (0x502), and writes unless started with `--allow-writes`, even if the Dart side has a bug.

## Notes

- Input uses CoreMIDI's MIDI 1.0 protocol port (Universal MIDI Packets); SysEx is reassembled from
  its 6-byte pieces. Output uses `MIDISendSysex`, which handles long messages.
- Only one program should talk to the pedal: close Ampero Editor while the helper runs.
- Builds and passes its tests on macOS 14 (Apple Silicon, 2026-11-28); CI builds and tests it on
  macOS too. Not yet run against a pedal.
