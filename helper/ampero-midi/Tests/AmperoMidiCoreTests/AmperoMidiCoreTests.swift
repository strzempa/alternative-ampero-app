import XCTest
@testable import AmperoMidiCore

final class HexTests: XCTestCase {
    func testRoundTrip() {
        XCTAssertEqual(Hex.parse("F0 21 25 7f"), [0xF0, 0x21, 0x25, 0x7F])
        XCTAssertEqual(Hex.parse("F02125"), [0xF0, 0x21, 0x25])
        XCTAssertEqual(Hex.format([0xF0, 0x05, 0xF7]), "F0 05 F7")
        XCTAssertNil(Hex.parse("F0 2"))
        XCTAssertNil(Hex.parse("zz"))
    }
}

final class GuardTests: XCTestCase {
    // F0 21 25 7F 'M' 'P' '-' '2' cmd id(4) data F7 - same bytes as core/test/frame_test.dart
    func frame(_ cmd: UInt8, _ id: UInt32, _ data: [UInt8] = []) -> [UInt8] {
        [0xF0, 0x21, 0x25, 0x7F, 0x4D, 0x50, 0x2D, 0x32, cmd,
         UInt8((id >> 24) & 0xFF), UInt8((id >> 16) & 0xFF), UInt8((id >> 8) & 0xFF), UInt8(id & 0xFF)]
            + data + [0xF7]
    }

    func testReadsPass() {
        XCTAssertNil(OutgoingGuard(allowWrites: false).reject(frame(0x11, 0x500)))
        XCTAssertNil(OutgoingGuard(allowWrites: false).reject(frame(0x11, 0x2060D)))
        XCTAssertEqual(OutgoingGuard.id(of: frame(0x11, 0x2060D)), 0x2060D)
    }

    func testFirmwareUpdateIsNeverSent() {
        XCTAssertNotNil(OutgoingGuard(allowWrites: true).reject(frame(0x11, 0x502)))
        XCTAssertNotNil(OutgoingGuard(allowWrites: true).reject(frame(0x12, 0x502)))
    }

    func testWritesNeedTheFlag() {
        XCTAssertNotNil(OutgoingGuard(allowWrites: false).reject(frame(0x12, 0x20020, [0x00, 0x78])))
        XCTAssertNil(OutgoingGuard(allowWrites: true).reject(frame(0x12, 0x20020, [0x00, 0x78])))
    }

    func testOnlyAmperoFrames() {
        let g = OutgoingGuard(allowWrites: true)
        XCTAssertNotNil(g.reject([0xF0, 0x7E, 0x7F, 0x06, 0x01, 0xF7]))          // universal identity request
        XCTAssertNotNil(g.reject(Array(frame(0x11, 0x500).dropLast())))          // no F7
        XCTAssertNotNil(g.reject(frame(0x11, 0x500, [0x80])))                     // not 7-bit
        XCTAssertNotNil(g.reject(frame(0x13, 0x500)))                             // unknown command
    }
}

final class AssemblerTests: XCTestCase {
    func roundTrip(_ message: [UInt8], split: Int) -> [[UInt8]] {
        var a = UMPSysexAssembler()
        let words = UMPSysexEncoder.words(message)
        var out: [[UInt8]] = []
        // feed in event packets of `split` messages (2 words each), as CoreMIDI may
        stride(from: 0, to: words.count, by: split * 2).forEach { i in
            out += a.feed(Array(words[i..<min(i + split * 2, words.count)]))
        }
        return out
    }

    func testShortMessageInOnePacket() {
        let m: [UInt8] = [0xF0, 0x21, 0x25, 0xF7]
        XCTAssertEqual(roundTrip(m, split: 1), [m])
    }

    func testLongMessageAcrossPackets() {
        let m: [UInt8] = [0xF0] + (0..<200).map { UInt8($0 % 128) } + [0xF7]
        XCTAssertEqual(roundTrip(m, split: 1), [m])
        XCTAssertEqual(roundTrip(m, split: 7), [m])
        XCTAssertEqual(roundTrip(m, split: 1000), [m])
    }

    func testExactMultipleOfSix() {
        let m: [UInt8] = [0xF0] + Array(repeating: 0x11, count: 12) + [0xF7]
        XCTAssertEqual(roundTrip(m, split: 1), [m])
    }

    func testOtherMessagesInBetweenAreSkipped() {
        var a = UMPSysexAssembler()
        let words = UMPSysexEncoder.words([0xF0] + Array(repeating: 0x01, count: 10) + [0xF7])
        // a MIDI 1.0 channel voice message (type 0x2, one word) between start and end
        let out = a.feed([words[0], words[1], 0x2090_3C64, words[2], words[3]])
        XCTAssertEqual(out, [[0xF0] + Array(repeating: 0x01, count: 10) + [0xF7]])
    }

    func testContinueWithoutStartIsIgnored() {
        var a = UMPSysexAssembler()
        let words = UMPSysexEncoder.words([0xF0] + Array(repeating: 0x01, count: 20) + [0xF7])
        XCTAssertEqual(a.feed(Array(words[2...])), [])
    }

    func testChannelMessagesOnlyConfirmedOnesWithWrites() {
        let off = OutgoingGuard(allowWrites: false)
        let on = OutgoingGuard(allowWrites: true)
        XCTAssertNotNil(off.rejectChannelMessage([0xB0, 48, 127]))
        XCTAssertNil(on.rejectChannelMessage([0xB0, 48, 127]))
        XCTAssertNil(on.rejectChannelMessage([0xC0, 18]))
        XCTAssertNotNil(on.rejectChannelMessage([0xB0, 61, 99]), "CC 61 is not confirmed")
        XCTAssertNotNil(on.rejectChannelMessage([0xB1, 48, 127]), "channel 2")
        XCTAssertNotNil(on.rejectChannelMessage([0x90, 60, 100]), "note on")
    }
}
