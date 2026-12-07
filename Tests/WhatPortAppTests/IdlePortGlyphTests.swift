import Testing
@testable import WhatPort
import WhatPortCore

// The grey glyph on an idle port's tile: a USB-C connector for Port N and,
// with no MagSafe connector symbol on macOS 14, the outline of the bolt an
// active MagSafe port shows.
@Suite struct IdlePortGlyphTests {
    @Test func usbCPortsShowTheConnector() {
        #expect(PortType.usbC.idleSymbolName == "cable.connector")
    }

    @Test func magSafeShowsTheBoltOutline() {
        #expect(PortType.magSafe.idleSymbolName == "bolt")
    }
}
