/// Second line of defence (the first is SafetyGuard in the Dart core): the helper sends only
/// Ampero editor frames, never firmware-update traffic, and no writes unless started with
/// --allow-writes. Frame layout: docs/PROTOCOL.md §2.
public struct OutgoingGuard {
    public static let header: [UInt8] = [0xF0, 0x21, 0x25, 0x7F, 0x4D, 0x50, 0x2D] // F0 21 25 7F 'M' 'P' '-'
    public static let read: UInt8 = 0x11
    public static let write: UInt8 = 0x12
    /// IDs never sent: 0x502 belongs to the firmware-update procedure.
    public static let deniedIds: Set<UInt32> = [0x502]

    public let allowWrites: Bool

    public init(allowWrites: Bool) {
        self.allowWrites = allowWrites
    }

    /// nil if the message may go to the pedal, otherwise the reason it may not.
    public func reject(_ message: [UInt8]) -> String? {
        guard message.count >= 14 else { return "too short for an Ampero frame (\(message.count) bytes)" }
        guard Array(message.prefix(7)) == Self.header else { return "not an Ampero editor frame" }
        guard message.last == 0xF7 else { return "SysEx must end with F7" }
        if let bad = message.dropFirst().dropLast().first(where: { $0 > 0x7F }) {
            return "byte \(Hex.format([bad])) inside SysEx is not 7-bit"
        }
        let command = message[8]
        guard command == Self.read || command == Self.write else {
            return "unknown command \(Hex.format([command]))"
        }
        let id = Self.id(of: message)
        if Self.deniedIds.contains(id) {
            return "0x\(String(id, radix: 16)) belongs to the firmware-update procedure: never sent"
        }
        if command == Self.write && !allowWrites {
            return "writes are disabled (start ampero-midi with --allow-writes once their format is confirmed)"
        }
        return nil
    }

    /// Channel messages the editor uses, channel 1 only (docs/PROTOCOL.md §10-§11): Bank Select,
    /// patch volume, Pre/Post, module on/off (CC 48-56), tempo (CC 73/74), and Program Change.
    public static let allowedControllers: Set<UInt8> = [0, 7, 8, 48, 49, 50, 51, 52, 53, 54, 55, 56, 73, 74]

    /// nil if a short MIDI message may go to the pedal, otherwise the reason it may not.
    public func rejectChannelMessage(_ message: [UInt8]) -> String? {
        guard allowWrites else { return "writes are disabled (start ampero-midi with --allow-writes)" }
        if message.count == 3, message[0] == 0xB0, Self.allowedControllers.contains(message[1]), message[2] < 0x80 {
            return nil
        }
        if message.count == 2, message[0] == 0xC0, message[1] < 0x80 { return nil }
        return "only Program Change and CC \(Self.allowedControllers.sorted()) on channel 1 are sent"
    }

    /// The 4-byte big-endian ID after the command byte.
    public static func id(of message: [UInt8]) -> UInt32 {
        guard message.count >= 13 else { return 0 }
        return message[9...12].reduce(UInt32(0)) { ($0 << 8) | UInt32($1) }
    }
}
