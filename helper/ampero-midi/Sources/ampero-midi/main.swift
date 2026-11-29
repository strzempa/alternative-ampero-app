// ampero-midi: CoreMIDI bridge for the Ampero MCP server. One JSON object per line.
//
// stdin (one request at a time; every request gets exactly one reply, in order):
//   {"op":"list"}                       -> {"op":"list","ok":true,"sources":[...],"destinations":[...]}
//   {"op":"open","name":"Ampero"}       -> {"op":"open","ok":true,"source":"...","destination":"..."}
//   {"op":"send","hex":"F0 21 ... F7"}  -> {"op":"send","ok":true}
//   {"op":"close"}                      -> {"op":"close","ok":true}
// stdout, at any time:
//   {"event":"sysex","hex":"F0 ... F7","t":<ms since start>}
//   {"event":"setup_changed"}           (a MIDI device was plugged in or removed)
// Errors: {"op":...,"ok":false,"error":"..."}. EOF on stdin ends the process.
//
// Flags: --allow-writes   let 0x12 (write) frames through; off by default
//        --log FILE       append every frame sent and received, with timestamps
//
// The helper only ever sends Ampero editor frames, never firmware-update IDs (OutgoingGuard).

import AmperoMidiCore
import CoreMIDI
import Foundation

let args = CommandLine.arguments
let allowWrites = args.contains("--allow-writes")
let logPath: String? = args.firstIndex(of: "--log").flatMap { $0 + 1 < args.count ? args[$0 + 1] : nil }
let guardRail = OutgoingGuard(allowWrites: allowWrites)
let started = Date()

// ------------------------------------------------------------------ output

let outLock = NSLock()

func emit(_ object: [String: Any]) {
    guard let data = try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys]) else { return }
    outLock.lock()
    FileHandle.standardOutput.write(data)
    FileHandle.standardOutput.write("\n".data(using: .utf8)!)
    outLock.unlock()
}

func ms() -> Int { Int(Date().timeIntervalSince(started) * 1000) }

let logHandle: FileHandle? = {
    guard let path = logPath else { return nil }
    if !FileManager.default.fileExists(atPath: path) {
        FileManager.default.createFile(atPath: path, contents: nil)
    }
    let h = FileHandle(forWritingAtPath: path)
    h?.seekToEndOfFile()
    return h
}()

func log(_ direction: String, _ bytes: [UInt8]) {
    guard let h = logHandle else { return }
    let line = "\(ms())\t\(direction)\t\(Hex.format(bytes))\n"
    outLock.lock()
    h.write(line.data(using: .utf8)!)
    outLock.unlock()
}

// ------------------------------------------------------------------ CoreMIDI

func name(of object: MIDIObjectRef) -> String {
    var cf: Unmanaged<CFString>?
    if MIDIObjectGetStringProperty(object, kMIDIPropertyDisplayName, &cf) == noErr, let s = cf?.takeRetainedValue() {
        return s as String
    }
    return "(unnamed)"
}

func endpoints(_ count: Int, _ get: (Int) -> MIDIEndpointRef) -> [(MIDIEndpointRef, String)] {
    (0..<count).map { i in
        let e = get(i)
        return (e, name(of: e))
    }
}

func sources() -> [(MIDIEndpointRef, String)] { endpoints(MIDIGetNumberOfSources()) { MIDIGetSource($0) } }
func destinations() -> [(MIDIEndpointRef, String)] { endpoints(MIDIGetNumberOfDestinations()) { MIDIGetDestination($0) } }

var client = MIDIClientRef()
var inPort = MIDIPortRef()
var outPort = MIDIPortRef()
var openSource: MIDIEndpointRef?
var openDestination: MIDIEndpointRef?
let assemblerLock = NSLock()
var assembler = UMPSysexAssembler()

func fail(_ what: String, _ status: OSStatus) -> Never {
    FileHandle.standardError.write("ampero-midi: \(what) failed (OSStatus \(status))\n".data(using: .utf8)!)
    exit(1)
}

var status = MIDIClientCreateWithBlock("Alternative Ampero App" as CFString, &client) { notification in
    if notification.pointee.messageID == .msgSetupChanged {
        emit(["event": "setup_changed"])
    }
}
if status != noErr { fail("MIDIClientCreate", status) }

status = MIDIInputPortCreateWithProtocol(client, "in" as CFString, ._1_0, &inPort) { list, _ in
    let wordsOffset = MemoryLayout<MIDIEventPacket>.offset(of: \MIDIEventPacket.words)!
    var messages: [[UInt8]] = []
    assemblerLock.lock()
    for packet in list.unsafeSequence() {
        let count = Int(packet.pointee.wordCount)
        let base = UnsafeRawPointer(packet).advanced(by: wordsOffset).assumingMemoryBound(to: UInt32.self)
        messages += assembler.feed(Array(UnsafeBufferPointer(start: base, count: count)))
    }
    assemblerLock.unlock()
    for m in messages {
        log("in", m)
        emit(["event": "sysex", "hex": Hex.format(m), "t": ms()])
    }
}
if status != noErr { fail("MIDIInputPortCreate", status) }
status = MIDIOutputPortCreate(client, "out" as CFString, &outPort)
if status != noErr { fail("MIDIOutputPortCreate", status) }

// ------------------------------------------------------------------ sending

/// Keeps the request and its bytes alive until CoreMIDI reports completion.
final class PendingSysex {
    let request: UnsafeMutablePointer<MIDISysexSendRequest>
    let bytes: UnsafeMutablePointer<UInt8>
    let done = DispatchSemaphore(value: 0)

    init(destination: MIDIEndpointRef, message: [UInt8]) {
        bytes = .allocate(capacity: message.count)
        bytes.initialize(from: message, count: message.count)
        request = .allocate(capacity: 1)
        request.initialize(to: MIDISysexSendRequest(
            destination: destination,
            data: UnsafePointer(bytes),
            bytesToSend: UInt32(message.count),
            complete: false,
            reserved: (0, 0, 0),
            completionProc: { req in
                let box = Unmanaged<PendingSysex>.fromOpaque(req.pointee.completionRefCon!).takeUnretainedValue()
                box.done.signal()
            },
            completionRefCon: nil
        ))
        request.pointee.completionRefCon = Unmanaged.passUnretained(self).toOpaque()
    }

    deinit {
        request.deinitialize(count: 1)
        request.deallocate()
        bytes.deallocate()
    }
}

func send(_ message: [UInt8]) -> String? {
    guard let destination = openDestination else { return "no device open; send {\"op\":\"open\"} first" }
    if let reason = guardRail.reject(message) { return reason }
    let pending = PendingSysex(destination: destination, message: message)
    let status = MIDISendSysex(pending.request)
    if status != noErr { return "MIDISendSysex failed (OSStatus \(status))" }
    if pending.done.wait(timeout: .now() + 5) == .timedOut {
        // CoreMIDI still holds the request: keep it alive rather than free memory it may touch.
        _ = Unmanaged.passRetained(pending)
        return "send timed out"
    }
    log("out", message)
    return nil
}

/// Program Change or Control Change (2-3 bytes), after the guard allowed it.
func sendShort(_ message: [UInt8]) -> String? {
    guard let destination = openDestination else { return "no device open; send {\"op\":\"open\"} first" }
    if let reason = guardRail.rejectChannelMessage(message) { return reason }
    var list = MIDIPacketList()
    let packet = MIDIPacketListInit(&list)
    _ = MIDIPacketListAdd(&list, MemoryLayout<MIDIPacketList>.size, packet, 0, message.count, message)
    let status = MIDISend(outPort, destination, &list)
    if status != noErr { return "MIDISend failed (OSStatus \(status))" }
    log("out", message)
    return nil
}

// ------------------------------------------------------------------ requests

func handle(_ request: [String: Any]) -> [String: Any] {
    let op = request["op"] as? String ?? ""
    func error(_ text: String) -> [String: Any] { ["op": op, "ok": false, "error": text] }

    switch op {
    case "list":
        return ["op": op, "ok": true,
                "sources": sources().map { $0.1 },
                "destinations": destinations().map { $0.1 }]

    case "open":
        let wanted = (request["name"] as? String ?? "Ampero").lowercased()
        guard let src = sources().first(where: { $0.1.lowercased().contains(wanted) }),
              let dst = destinations().first(where: { $0.1.lowercased().contains(wanted) })
        else {
            return error("no MIDI source and destination named like \"\(wanted)\"; is the pedal connected over USB? (try op list)")
        }
        if let old = openSource { MIDIPortDisconnectSource(inPort, old) }
        let status = MIDIPortConnectSource(inPort, src.0, nil)
        if status != noErr { return error("MIDIPortConnectSource failed (OSStatus \(status))") }
        openSource = src.0
        openDestination = dst.0
        return ["op": op, "ok": true, "source": src.1, "destination": dst.1,
                "allow_writes": allowWrites]

    case "send":
        guard let text = request["hex"] as? String, let bytes = Hex.parse(text) else {
            return error("\"hex\" must be a hex string like \"F0 21 ... F7\"")
        }
        let problem = bytes.first == 0xF0 ? send(bytes) : sendShort(bytes)
        if let problem { return error(problem) }
        return ["op": op, "ok": true]

    case "close":
        if let src = openSource { MIDIPortDisconnectSource(inPort, src) }
        openSource = nil
        openDestination = nil
        return ["op": op, "ok": true]

    default:
        return error("unknown op; use list, open, send or close")
    }
}

// Typed by hand in a terminal: say that we are waiting, on stderr so stdout stays pure JSON.
if isatty(STDIN_FILENO) != 0 {
    FileHandle.standardError.write("""
    ampero-midi ready\(allowWrites ? " (writes allowed)" : ""). Type one JSON request per line, e.g. {"op":"list"}
    Ctrl+D to quit. Do not paste several lines into the shell before the helper has started.

    """.data(using: .utf8)!)
}

// stdin on its own thread; CoreMIDI callbacks arrive on CoreMIDI's threads; main runs the loop.
Thread.detachNewThread {
    while let line = readLine() {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty { continue }
        guard let data = trimmed.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else {
            emit(["ok": false, "error": "not a JSON object"])
            continue
        }
        emit(handle(object))
    }
    if let src = openSource { MIDIPortDisconnectSource(inPort, src) }
    MIDIClientDispose(client)
    exit(0)
}

RunLoop.main.run()
