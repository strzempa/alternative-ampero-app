// swift-tools-version:5.9
// ampero-midi: a small CoreMIDI bridge for the Ampero MCP server (docs/MIDI_HELPER.md).
import PackageDescription

let package = Package(
    name: "ampero-midi",
    platforms: [.macOS(.v11)],
    targets: [
        // Pure Swift, no CoreMIDI: hex, frame checks, UMP SysEx reassembly. Tested.
        .target(name: "AmperoMidiCore"),
        // The CoreMIDI process the server talks to over stdin/stdout (JSON lines).
        .executableTarget(name: "ampero-midi", dependencies: ["AmperoMidiCore"]),
        .testTarget(name: "AmperoMidiCoreTests", dependencies: ["AmperoMidiCore"]),
    ]
)
