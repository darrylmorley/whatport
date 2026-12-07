import Testing
@testable import WhatPort
import WhatPortCore

// What a port is doing, in a few words: the list row's summary, now shared
// with the detail view's header.
@Suite struct PortSummaryTextTests {
    private let usbLane = LaneState(transport: .usb, powerLevel: .on, client: nil)

    @Test func aLifecyclePhaseLeads() {
        let port = PortState(id: 1, ccConnected: true)
        #expect(PortSummaryText.text(for: port, lifecyclePhase: .detecting) == "Detecting\u{2026}")
        #expect(PortSummaryText.text(for: port, lifecyclePhase: .negotiating) == "Negotiating\u{2026}")
    }

    @Test func anIdlePortIsIdle() {
        #expect(PortSummaryText.text(for: PortState(id: 1)) == "Idle")
    }

    @Test func aThunderboltLinkShowsGenerationLanesAndSpeed() {
        let port = PortState(
            id: 2,
            lane0: LaneState(transport: .thunderbolt, powerLevel: .on, client: nil),
            ccConnected: true,
            thunderboltLink: ThunderboltLinkState(generation: .tb4, perLaneGbps: 20, txLanes: 2, rxLanes: 2)
        )
        #expect(PortSummaryText.text(for: port) == "TB4 Dual-Lane, 40 Gbps")
    }

    @Test func aUSBLinkShowsItsSpeed() {
        let port = PortState(id: 3, lane0: usbLane, usbSpeed: .superSpeedPlus)
        #expect(PortSummaryText.text(for: port) == "USB3, 10 Gbps")
    }

    @Test func aBareCableSaysSo() {
        #expect(PortSummaryText.text(for: PortState(id: 1, ccConnected: true)) == "Cable Connected")
    }

    // Review finding: the moved branches not covered above.
    @Test func aDisplayPortLinkShowsItsLanes() {
        let dp = LaneState(transport: .displayPort, powerLevel: .on, client: nil)
        #expect(PortSummaryText.text(for: PortState(id: 1, lane0: dp, lane1: dp)) == "DP Alt-Mode, 2 Lanes")
    }

    @Test func aUSB2LinkShowsItsSpeed() {
        #expect(PortSummaryText.text(for: PortState(id: 1, usb2Active: true)) == "USB2, 480 Mbps")
    }

    @Test func aChargerShowsTheChargeState() {
        let power = PortPower(watts: 30, current: 0, voltage: 20000, configuredVoltage: 20000, configuredCurrent: 0, vconnCurrent: 0, direction: .incoming)
        let port = PortState(id: 1, ccConnected: true, power: power)
        #expect(PortSummaryText.text(for: port, isCharging: true) == "Charging")
        #expect(PortSummaryText.text(for: port, fullyCharged: true) == "Battery Full")
        #expect(PortSummaryText.text(for: port) == "Charger Connected")
    }
}
