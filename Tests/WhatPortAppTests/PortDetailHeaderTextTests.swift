import Testing
@testable import WhatPort
import WhatPortCore

// The detail view's header: the device name with the list row's second
// line under it, or the port's own name with what it is doing.
@Suite struct PortDetailHeaderTextTests {
    @Test func aNamedDeviceMatchesTheListRow() {
        let text = PortRowText.detailHeader(deviceName: "Studio Display", isActive: true, portLabel: "Port 2", speed: "40 Gbps", summary: "TB4 Dual-Lane, 40 Gbps")
        #expect(text == PortRowText(deviceName: "Studio Display", isActive: true, portLabel: "Port 2", speed: "40 Gbps", summary: "TB4 Dual-Lane, 40 Gbps"))
    }

    @Test func withoutANameThePortLeads() {
        let text = PortRowText.detailHeader(deviceName: nil, isActive: true, portLabel: "MagSafe", speed: nil, summary: "Charging")
        #expect(text.title == "MagSafe")
        #expect(text.subtitle == "Charging")
    }

    @Test func anIdlePortIgnoresAStaleName() {
        let text = PortRowText.detailHeader(deviceName: "Old Drive", isActive: false, portLabel: "Port 1", speed: nil, summary: "Idle")
        #expect(text.title == "Port 1")
        #expect(text.subtitle == "Idle")
    }

    // Review finding: the header showed "Idle" while the list row said
    // "Detecting…"; the detail view now passes the lifecycle phase.
    @Test func theDetailHeaderShowsTheLifecyclePhase() {
        let text = PortDetailView.headerText(for: PortState(id: 1, ccConnected: true), lifecyclePhase: .detecting, isCharging: false, fullyCharged: false)
        #expect(text.title == "Port 1")
        #expect(text.subtitle == "Detecting\u{2026}")
    }

    // The pill already says "Idle" (or "Charging"): the subtitle does not
    // repeat it.
    @Test func theSubtitleIsDroppedWhenItRepeatsThePill() {
        #expect(PortDetailView.headerSubtitle("Idle", chipLabel: "Idle") == nil)
        #expect(PortDetailView.headerSubtitle("Port 2 \u{00B7} 40 Gbps", chipLabel: "Thunderbolt") == "Port 2 \u{00B7} 40 Gbps")
    }

    // One row each, so neither wraps mid-value at the default text size.
    @Test func portSupportsSplitsIntoCeilingAndPerLaneRows() {
        let rows = PortDetailView.portSupportsRows(generationLabel: "TB5", maxLanes: 2, perLaneGbps: 40)
        #expect(rows.map(\.label) == ["Port Supports", "Per Lane"])
        #expect(rows.map(\.value) == ["Up to TB5, Dual-Lane", "40 Gbps"])
    }
}
