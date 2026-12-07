import Testing
@testable import WhatPort

// An active port's row in the popover's Ports card: the device name with
// the port and link speed under it, or the summary with just the port.
@Suite struct PortRowTextTests {
    @Test func aNamedDeviceIsTheTitleWithPortAndSpeedBelow() {
        let text = PortRowText(deviceName: "Studio Display", isActive: true, portLabel: "Port 2", speed: "40 Gbps", summary: "TB4 Dual-Lane, 40 Gbps")
        #expect(text.title == "Studio Display")
        #expect(text.subtitle == "Port 2 \u{00B7} 40 Gbps")
    }

    // A named device with no data link (power only) keeps its summary.
    @Test func aNamedDeviceWithoutALinkSpeedShowsTheSummary() {
        let text = PortRowText(deviceName: "Hub", isActive: true, portLabel: "Port 1", speed: nil, summary: "Charger Connected")
        #expect(text.subtitle == "Port 1 \u{00B7} Charger Connected")
    }

    @Test func withoutADeviceNameTheSummaryIsTheTitle() {
        let text = PortRowText(deviceName: nil, isActive: true, portLabel: "MagSafe", speed: nil, summary: "Charging")
        #expect(text.title == "Charging")
        #expect(text.subtitle == "MagSafe")
    }

    // A port mid-lifecycle is drawn before isActive flips: a stale device
    // name must not show then.
    // A port that stays active through a replug is detecting again: the
    // name from before the replug must not show beside "Detecting…".
    @Test func aDeviceNameIsIgnoredWhileThePortIsConnecting() {
        let text = PortRowText(deviceName: "Old Drive", isActive: true, isConnecting: true, portLabel: "Port 1", speed: "10 Gbps", summary: "Detecting\u{2026}")
        #expect(text.title == "Detecting\u{2026}")
        #expect(text.subtitle == "Port 1")
    }

    @Test func theDetailHeaderIgnoresTheNameWhileConnecting() {
        let text = PortRowText.detailHeader(deviceName: "Old Drive", isActive: true, isConnecting: true, portLabel: "Port 1", speed: nil, summary: "Negotiating\u{2026}")
        #expect(text.title == "Port 1")
        #expect(text.subtitle == "Negotiating\u{2026}")
    }

    @Test func aDeviceNameIsIgnoredUntilThePortIsActive() {
        let text = PortRowText(deviceName: "Old Drive", isActive: false, portLabel: "Port 1", speed: nil, summary: "Detecting\u{2026}")
        #expect(text.title == "Detecting\u{2026}")
        #expect(text.subtitle == "Port 1")
    }
}
