# ampero-midi for Windows (experimental)

The Windows counterpart of [helper/ampero-midi](../ampero-midi) (Swift/CoreMIDI, macOS): same
JSON-lines protocol on stdin/stdout, same safety rules (`guard.go` mirrors `OutgoingGuard.swift`),
built on WinMM in pure Go, so it cross-compiles without a C toolchain.

**Not yet run against a pedal.** If you have Windows and an Ampero, please test and report:
[issues](https://github.com/strzempa/alternative-ampero-app/issues).

```sh
go test ./...                                     # guard + assembler tests, any OS
GOOS=windows GOARCH=amd64 go build -o ampero-midi.exe .
```

```bat
echo {"op":"list"} | ampero-midi.exe
```

Differences from the macOS helper: no `setup_changed` event (plugging the pedal in or out is not
reported); SysEx input uses 8 x 4 KB WinMM buffers.
