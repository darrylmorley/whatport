import Foundation

// Reads a display's serial number from its raw EDID bytes.
//
// Prefers the text serial (a display descriptor tagged 0xFF, bytes 54-125),
// then the 32-bit serial in bytes 12-15. Many panels put a placeholder in
// the 32-bit field, so those count as no serial: each value below appears on
// 3 or more different display models in the probe-33 corpus (tallied
// 2026-12-14 by product code, bytes 8-11).
public enum EDIDSerial {
    private static let header: [UInt8] = [0x00, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0x00]
    static let placeholderSerials: Set<UInt32> = [0, 0x0101_0101, 1, 0x5445, 0xFFFF_FFFF, 0x1400_0000]

    public static func serial(from data: Data) -> String? {
        // Copy to a 0-based array: Data can be a slice with a non-zero start.
        let bytes = [UInt8](data)
        guard bytes.count >= 128, Array(bytes[0..<8]) == header else { return nil }
        if let text = textSerial(bytes) { return text }
        let number = numericSerial(bytes)
        guard !placeholderSerials.contains(number) else { return nil }
        return String(number)
    }

    // Bytes 12-15, little-endian. macOS publishes the same value as SerialNumber.
    static func numericSerial(_ bytes: [UInt8]) -> UInt32 {
        UInt32(bytes[12]) | UInt32(bytes[13]) << 8 | UInt32(bytes[14]) << 16 | UInt32(bytes[15]) << 24
    }

    // Four 18-byte descriptors at 54, 72, 90, 108. A display descriptor
    // starts 00 00 00 <tag> 00; its text is bytes 5-17, ended by 0x0A.
    static func textSerial(_ bytes: [UInt8]) -> String? {
        for offset in stride(from: 54, through: 108, by: 18) {
            let descriptor = Array(bytes[offset..<offset + 18])
            guard descriptor[0] == 0, descriptor[1] == 0, descriptor[2] == 0, descriptor[3] == 0xFF else { continue }
            // Text ends at 0x0A; some panels pad with 0x00 instead.
            let text = descriptor[5..<18].prefix { $0 != 0x0A && $0 != 0x00 }
            let serial = String(decoding: text, as: UTF8.self)
                .trimmingCharacters(in: .whitespacesAndNewlines.union(.controlCharacters))
            let printable = serial.unicodeScalars.allSatisfy { $0.value >= 0x20 && $0.value < 0x7F }
            if !serial.isEmpty, printable, serial.contains(where: { $0 != "0" }) { return serial }
        }
        return nil
    }
}
