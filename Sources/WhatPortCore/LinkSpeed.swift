import Foundation

// A negotiated link speed, carried by linkSpeedChanged so the same event works
// for any protocol: `label` is the display string (e.g. "480 Mbps", "5.4 Gbps",
// "40 Gbps") and `mbps` is a comparable value (handles sub-Gbps USB speeds that
// an integer Gbps would round to zero), used to tell an upgrade from a downgrade.
// Lives outside the Pro event files because the popover (public build) uses it.
public struct LinkSpeed: Sendable, Codable, Equatable {
    public let mbps: Int
    public let label: String

    public init(mbps: Int, label: String) {
        self.mbps = mbps
        self.label = label
    }
}

public extension PortState {
    /// The port's current negotiated link speed across any protocol (TB, USB,
    /// DP), or nil when nothing is linked. Shared by the detail panel, the
    /// popover, the connect-row descriptor and the link-speed change detector
    /// so they agree.
    var linkSpeed: LinkSpeed? {
        // Thunderbolt reports an aggregate Gbps directly. thunderboltLink can
        // survive an unplug as a stale registry value (same cause as
        // PortState.primaryProtocol): isActive is not enough corroboration,
        // since a plain USB-C PD charger trips CC and would resurface it.
        // Only a lane actually trained as Thunderbolt proves the link is
        // real. Gating here, rather than only at the linkSpeedChanged call
        // site, also keeps a stale figure out of the persisted EventContext
        // (linkSummary) for events unrelated to a link-speed comparison,
        // e.g. a counter event recorded while the port is idle.
        if let tb = thunderboltLink, tb.totalGbps > 0, hasLiveThunderboltLink {
            return LinkSpeed(mbps: tb.totalGbps * 1000, label: "\(tb.totalGbps) Gbps")
        }
        // Active USB/DP transports report a rate string; take the fastest.
        let transportSpeeds = liveTransports.compactMap { transport -> LinkSpeed? in
            guard !transport.dataRate.isEmpty, let mbps = Self.parseMbps(transport.dataRate), mbps > 0 else { return nil }
            return LinkSpeed(mbps: mbps, label: transport.dataRate)
        }
        if let fastest = transportSpeeds.max(by: { $0.mbps < $1.mbps }) {
            return fastest
        }
        // Fallbacks: USB device speed, then the raw DP link rate.
        if let usb = usbSpeed {
            return LinkSpeed(mbps: Self.usbMbps(usb), label: usb.label)
        }
        // The raw rate ("5.40Gbps/lane (HBR2)") is relabelled like the other
        // speeds, since the label reaches the popover row and tile.
        if !dpLinkRate.isEmpty, let mbps = Self.parseMbps(dpLinkRate), mbps > 0 {
            return LinkSpeed(mbps: mbps, label: Self.gbpsLabel(mbps))
        }
        return nil
    }

    // Pull the first number + Gbps/Mbps unit out of a rate string like "5.4 Gbps"
    // or "5.40Gbps/lane (HBR2)" and return megabits per second.
    static func parseMbps(_ rate: String) -> Int? {
        let scanner = Scanner(string: rate)
        _ = scanner.scanUpToCharacters(from: .decimalDigits)
        guard let value = scanner.scanDouble() else { return nil }
        let lower = rate.lowercased()
        if lower.contains("gbps") { return Int((value * 1000).rounded()) }
        if lower.contains("mbps") { return Int(value.rounded()) }
        return nil
    }

    // "5.4 Gbps", or "20 Gbps" for a whole figure: one decimal at most, as
    // the other link-speed labels.
    private static func gbpsLabel(_ mbps: Int) -> String {
        let tenths = (mbps + 50) / 100
        if tenths % 10 == 0 { return "\(tenths / 10) Gbps" }
        return "\(tenths / 10).\(tenths % 10) Gbps"
    }

    private static func usbMbps(_ speed: USBSpeed) -> Int {
        switch speed {
        case .lowSpeed:       return 2      // ~1.5 Mbps
        case .fullSpeed:      return 12
        case .highSpeed:      return 480
        case .superSpeed:     return 5000
        case .superSpeedPlus: return 10000
        case .superSpeed2x2:  return 20000
        }
    }
}
