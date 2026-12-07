import Foundation

// The popover's at-a-glance figures: what its tiles and power graph show,
// derived from the current ports and the last minute of power samples. Pure
// values; the SwiftUI layer formats them.
public struct PopoverSummary: Sendable, Equatable {
    public struct FastestLink: Sendable, Equatable {
        public let portID: Int
        public let speed: LinkSpeed
        /// Set only when the link is a live Thunderbolt link.
        public let thunderboltGeneration: TBGeneration?
    }

    public let portCount: Int
    /// Active ports' IDs, in the order the ports are listed.
    public let activePortIDs: [Int]
    public let wattsIn: Double
    public let wattsOut: Double
    /// Ports the Mac is supplying power to right now.
    public let poweredDeviceCount: Int
    /// The charger on the port supplying the most power. Nil when that
    /// port's charger is unidentified, rather than naming a smaller one.
    public let chargerName: String?
    /// Whether any port holds an incoming power reading (even 0 W).
    public let hasPowerInReading: Bool
    public let fastestLink: FastestLink?
    /// Total incoming watts per snapshot over the last minute, oldest first.
    public let incomingPowerSeries: [Double]

    public var incomingPeakWatts: Double { incomingPowerSeries.max() ?? 0 }

    public var incomingLowWatts: Double { incomingPowerSeries.min() ?? 0 }

    public var incomingAverageWatts: Double {
        guard !incomingPowerSeries.isEmpty else { return 0 }
        return incomingPowerSeries.reduce(0, +) / Double(incomingPowerSeries.count)
    }

    public var hasRecentIncomingPower: Bool { incomingPowerSeries.contains { $0 > 0 } }

    public init(ports: [PortState], incomingPowerHistory: [PowerSample]) {
        portCount = ports.count
        activePortIDs = ports.filter(\.isActive).map(\.id)

        let incoming = ports.filter { $0.power?.direction == .incoming }
        let outgoing = ports.filter { $0.power?.direction == .outgoing }
        wattsIn = incoming.reduce(0) { $0 + ($1.power?.watts ?? 0) }
        wattsOut = outgoing.reduce(0) { $0 + ($1.power?.watts ?? 0) }
        poweredDeviceCount = outgoing.filter { ($0.power?.watts ?? 0) > 0 }.count

        hasPowerInReading = !incoming.isEmpty
        chargerName = incoming
            .max { ($0.power?.watts ?? 0) < ($1.power?.watts ?? 0) }?
            .charger.map(ChargerDisplayName.name(for:))

        // Active ports only: an idle port can keep a stale USB speed.
        fastestLink = ports
            .filter(\.isActive)
            .compactMap { port -> FastestLink? in
                guard let speed = port.linkSpeed else { return nil }
                let generation = port.hasLiveThunderboltLink ? port.thunderboltLink?.generation : nil
                return FastestLink(portID: port.id, speed: speed, thunderboltGeneration: generation)
            }
            .max { $0.speed.mbps < $1.speed.mbps }

        incomingPowerSeries = incomingPowerHistory.map(\.watts)
    }
}
