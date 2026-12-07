import Testing
@testable import WhatPortCore

// The DisplayPort fallback reads the PHY's raw rate ("5.40Gbps/lane (HBR2)").
// Its label reaches the popover row and the Fastest Link tile, so it is
// written like the other link speeds.
@Suite struct LinkSpeedTests {
    @Test func theRawDisplayPortRateIsLabelledLikeOtherSpeeds() {
        var port = PortState(id: 1)
        port.dpLinkRate = "5.40Gbps/lane (HBR2)"
        #expect(port.linkSpeed?.label == "5.4 Gbps")
        #expect(port.linkSpeed?.mbps == 5_400)
    }

    @Test func theLabelRoundsToOneDecimal() {
        var port = PortState(id: 1)
        port.dpLinkRate = "1.66Gbps/lane"
        #expect(port.linkSpeed?.label == "1.7 Gbps")
    }

    @Test func aWholeDisplayPortRateHasNoDecimal() {
        var port = PortState(id: 1)
        port.dpLinkRate = "20.00Gbps/lane (UHBR20)"
        #expect(port.linkSpeed?.label == "20 Gbps")
    }
}
