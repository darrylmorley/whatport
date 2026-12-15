import Foundation
import Testing
@testable import WhatPortCore

private func edid(serial: UInt32, text: String? = nil) -> Data {
    var bytes = [UInt8](repeating: 0, count: 128)
    bytes[0..<8] = [0x00, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0x00]
    bytes[12] = UInt8(serial & 0xFF)
    bytes[13] = UInt8(serial >> 8 & 0xFF)
    bytes[14] = UInt8(serial >> 16 & 0xFF)
    bytes[15] = UInt8(serial >> 24)
    if let text {
        // Second descriptor slot (72); the first stays a timing descriptor.
        bytes[72..<77] = [0, 0, 0, 0xFF, 0]
        var payload = Array(text.utf8.prefix(13))
        if payload.count < 13 { payload.append(0x0A) }
        while payload.count < 13 { payload.append(0x20) }
        bytes[77..<90] = payload[...]
        bytes[54] = 0x01 // timing descriptor, not a display descriptor
    }
    return Data(bytes)
}

@Test func numericSerialIsLittleEndian() {
    #expect(EDIDSerial.serial(from: edid(serial: 0x3038_344C)) == String(0x3038_344C))
}

@Test func placeholderSerialsAreNone() {
    #expect(EDIDSerial.serial(from: edid(serial: 0)) == nil)
    #expect(EDIDSerial.serial(from: edid(serial: 0x0101_0101)) == nil)
}

@Test func textSerialWins() {
    #expect(EDIDSerial.serial(from: edid(serial: 12345, text: "C02XK1ABCD")) == "C02XK1ABCD")
    #expect(EDIDSerial.serial(from: edid(serial: 0, text: "ABCDEFGHIJKLM")) == "ABCDEFGHIJKLM")
}

@Test func blankOrZeroTextSerialFallsBack() {
    #expect(EDIDSerial.serial(from: edid(serial: 777, text: "   ")) == "777")
    #expect(EDIDSerial.serial(from: edid(serial: 777, text: "0000000")) == "777")
}

@Test func nulPaddedTextSerialFallsBack() {
    var bytes = [UInt8](edid(serial: 12345, text: "X"))
    bytes[77..<90] = ArraySlice(repeating: 0, count: 13)
    #expect(EDIDSerial.serial(from: Data(bytes)) == "12345")
    bytes[77..<82] = [0x41, 0x42, 0x43, 0, 0]
    #expect(EDIDSerial.serial(from: Data(bytes)) == "ABC")
}

@Test func corpusPlaceholdersAreNone() {
    for value: UInt32 in [1, 0x5445, 0xFFFF_FFFF, 0x1400_0000] {
        #expect(EDIDSerial.serial(from: edid(serial: value)) == nil)
    }
}

@Test func rejectsBadHeaderOrShortData() {
    var bytes = [UInt8](edid(serial: 5))
    bytes[0] = 1
    #expect(EDIDSerial.serial(from: Data(bytes)) == nil)
    #expect(EDIDSerial.serial(from: edid(serial: 5).prefix(127)) == nil)
}

@Test func sliceWithNonZeroStartIndexParses() {
    let padded = Data([9, 9]) + edid(serial: 42)
    #expect(EDIDSerial.serial(from: padded.dropFirst(2)) == "42")
}

@Test func portManagerCarriesDisplaySerialFromActiveDPOnly() {
    let manager = PortManager()
    manager.applySnapshot(PortManagerSnapshot(
        phyData: [PhyInput(phyID: 0, portNumber: 1, lane0Transport: "DisplayPort", lane0PowerLevel: "on")],
        tbData: [ThunderboltInput(socketID: 1)],
        dpTransport: [
            DPTransportInput(portNumber: 1, active: true, displaySerial: "B"),
            DPTransportInput(portNumber: 1, active: true, displaySerial: "A"),
            DPTransportInput(portNumber: 1, active: false, displaySerial: "STALE"),
        ]
    ))
    #expect(manager.ports.first { $0.id == 1 }?.displaySerials == ["A", "B"])
}

// Differential check against macOS: on every unredacted probe-33 EDID, the
// parser's 32-bit serial equals the SerialNumber macOS publishes beside it.
@Test(.enabled(if: ProbeCorpus.isAvailable))
func corpusNumericSerialMatchesPublishedSerialNumber() throws {
    var checked = 0, mismatches: [String] = []
    for machine in ProbeCorpus.machines {
        guard let output = machine.probe("33_displayport_capability.json") else { continue }
        var pendingEDID: [UInt8]?
        for line in output.split(separator: "\n") {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("EDID = <"), !trimmed.contains("redacted"),
               let hex = trimmed.split(separator: " ").last {
                pendingEDID = bytes(fromHex: String(hex))
            } else if trimmed.hasPrefix("Metadata.SerialNumber = "), let edid = pendingEDID {
                pendingEDID = nil
                guard edid.count >= 128 else { continue }
                guard let published = UInt32(trimmed.dropFirst("Metadata.SerialNumber = ".count)) else { continue }
                checked += 1
                if EDIDSerial.numericSerial(edid) != published { mismatches.append(machine.name) }
                // Whatever the parser returns must be non-empty, never a placeholder.
                if let serial = EDIDSerial.serial(from: Data(edid)) {
                    #expect(!serial.isEmpty && serial != "0" && serial != "16843009")
                    #expect(serial.unicodeScalars.allSatisfy { $0.value >= 0x20 && $0.value < 0x7F }, "unprintable serial on \(machine.name)")
                }
            }
        }
    }
    #expect(checked > 100, "only \(checked) EDIDs checked")
    #expect(mismatches.isEmpty, "mismatched on \(mismatches.prefix(5))")
}

private func bytes(fromHex hex: String) -> [UInt8] {
    var result: [UInt8] = []
    var index = hex.startIndex
    while index < hex.endIndex, let next = hex.index(index, offsetBy: 2, limitedBy: hex.endIndex) {
        if let byte = UInt8(hex[index..<next], radix: 16) { result.append(byte) }
        index = next
    }
    return result
}
