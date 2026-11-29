/// Rebuilds complete SysEx messages (F0 ... F7) from incoming MIDI.
///
/// CoreMIDI's MIDI 1.0-protocol input delivers Universal MIDI Packets: SysEx arrives as 64-bit
/// "data" messages (message type 0x3), up to 6 bytes each, marked complete / start / continue / end.
public struct UMPSysexAssembler {
    private var buffer: [UInt8] = []
    private var collecting = false

    /// Longest message we keep; anything longer is dropped (a preset dump is a few KB).
    public static let maxLength = 1 << 20

    public init() {}

    /// Feed the words of one event packet; returns the SysEx messages it completed.
    public mutating func feed(_ words: [UInt32]) -> [[UInt8]] {
        var out: [[UInt8]] = []
        var i = 0
        while i < words.count {
            let messageType = words[i] >> 28
            let size = Self.wordCount(messageType)
            guard messageType == 0x3, i + 1 < words.count else {
                i += size
                continue
            }
            let w0 = words[i], w1 = words[i + 1]
            let status = (w0 >> 20) & 0xF
            let count = min(Int((w0 >> 16) & 0xF), 6)
            let all: [UInt8] = [
                UInt8((w0 >> 8) & 0xFF), UInt8(w0 & 0xFF),
                UInt8((w1 >> 24) & 0xFF), UInt8((w1 >> 16) & 0xFF), UInt8((w1 >> 8) & 0xFF), UInt8(w1 & 0xFF),
            ]
            let data = Array(all.prefix(count))
            switch status {
            case 0x0: // complete in one packet
                out.append([0xF0] + data + [0xF7])
                collecting = false
                buffer = []
            case 0x1: // start
                buffer = [0xF0] + data
                collecting = true
            case 0x2: // continue
                if collecting { append(data) }
            case 0x3: // end
                if collecting {
                    append(data)
                    if collecting { out.append(buffer + [0xF7]) }
                }
                collecting = false
                buffer = []
            default:
                break
            }
            i += size
        }
        return out
    }

    private mutating func append(_ data: [UInt8]) {
        buffer += data
        if buffer.count > Self.maxLength {
            collecting = false
            buffer = []
        }
    }

    /// Words per UMP message type (M2-104-UM, table 4).
    static func wordCount(_ messageType: UInt32) -> Int {
        switch messageType {
        case 0x0, 0x1, 0x2, 0x6, 0x7: return 1
        case 0x3, 0x4, 0x8, 0x9, 0xA: return 2
        case 0xB, 0xC: return 3
        default: return 4 // 0x5, 0xD, 0xE, 0xF
        }
    }
}

/// Splits a SysEx message (with F0/F7) into UMP data-64 words for a group. Used by the tests,
/// and documents the inverse of the assembler.
public enum UMPSysexEncoder {
    public static func words(_ message: [UInt8], group: UInt32 = 0) -> [UInt32] {
        var body = Array(message)
        if body.first == 0xF0 { body.removeFirst() }
        if body.last == 0xF7 { body.removeLast() }
        var chunks: [[UInt8]] = stride(from: 0, to: body.count, by: 6).map { Array(body[$0..<min($0 + 6, body.count)]) }
        if chunks.isEmpty { chunks = [[]] }
        var out: [UInt32] = []
        for (n, chunk) in chunks.enumerated() {
            let status: UInt32 = chunks.count == 1 ? 0 : (n == 0 ? 1 : (n == chunks.count - 1 ? 3 : 2))
            let b = chunk + Array(repeating: 0, count: 6 - chunk.count)
            out.append(0x3000_0000 | (group << 24) | (status << 20) | (UInt32(chunk.count) << 16)
                | (UInt32(b[0]) << 8) | UInt32(b[1]))
            out.append((UInt32(b[2]) << 24) | (UInt32(b[3]) << 16) | (UInt32(b[4]) << 8) | UInt32(b[5]))
        }
        return out
    }
}
