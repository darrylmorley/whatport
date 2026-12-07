import Foundation
import WhatPortCore

// The text on the popover's four tiles. A tile is empty (outline style)
// when it has no reading to show.
struct PopoverTileText: Equatable {
    let value: String
    let detail: String
    let empty: Bool
}

enum PopoverTiles {
    static func powerIn(_ summary: PopoverSummary, chargingStatus: ChargingStatus?, wallWatts: Double? = nil, noBattery: Bool = false, locale: Locale = .current) -> PopoverTileText {
        guard summary.wattsIn > 0 else {
            // A charge state means a charger is connected. With a port
            // reading it is a real 0 W; with none, the Mac may be taking power
            // the app could not attribute: the SMC wall draw if there is one,
            // otherwise a dash.
            let wallDraw = wallWatts.flatMap { $0 >= PortListView.minimumWallPowerWatts ? $0 : nil }
            if let chargingStatus {
                let value: String
                if summary.hasPowerInReading {
                    value = "0 W"
                } else if let wallDraw {
                    // No port holds the reading, but the SMC measures it.
                    value = WattsFormat.string(wallDraw, locale: locale)
                } else {
                    value = "\u{2014}"
                }
                return PopoverTileText(value: value, detail: summary.chargerName ?? PopoverHeaderStatus.label(chargingStatus), empty: false)
            }
            // A Mac with no battery installed has no charge state; its SMC
            // wall draw is its power in, as the header decides the same way.
            // This applies only while no port holds a reading. When the
            // battery node says there is no battery but the rails read 0 (USB-PD
            // negotiation, wake), the draw is unknown and shows as a dash.
            if noBattery || wallDraw != nil, !summary.hasPowerInReading {
                let value = wallDraw.map { WattsFormat.string($0, locale: locale) } ?? "\u{2014}"
                return PopoverTileText(value: value, detail: "From Wall", empty: false)
            }
            return PopoverTileText(value: "0 W", detail: "No Charger", empty: true)
        }
        let detail = summary.chargerName ?? chargingStatus.map(PopoverHeaderStatus.label) ?? "Charger Connected"
        return PopoverTileText(value: WattsFormat.string(summary.wattsIn, locale: locale), detail: detail, empty: false)
    }

    static func powerOut(_ summary: PopoverSummary, locale: Locale = .current) -> PopoverTileText {
        guard summary.poweredDeviceCount > 0 else {
            return PopoverTileText(value: "0 W", detail: "Nothing Powered", empty: true)
        }
        let count = summary.poweredDeviceCount
        return PopoverTileText(
            value: WattsFormat.string(summary.wattsOut, locale: locale),
            detail: "To \(count) Device\(count == 1 ? "" : "s")",
            empty: false
        )
    }

    static func activePorts(_ summary: PopoverSummary, ports: [PortState]) -> PopoverTileText {
        let value = "\(summary.activePortIDs.count) of \(summary.portCount)"
        guard !summary.activePortIDs.isEmpty else {
            return PopoverTileText(value: value, detail: "Nothing Connected", empty: true)
        }
        let labels = summary.activePortIDs.compactMap { id in ports.first { $0.id == id }?.listLabel }
        // Two names fit the one-line detail; the rest are counted.
        let shown = labels.prefix(2).joined(separator: ", ")
        let detail = labels.count > 2 ? "\(shown) +\(labels.count - 2)" : shown
        return PopoverTileText(value: value, detail: detail, empty: false)
    }

    static func fastestLink(_ summary: PopoverSummary, ports: [PortState]) -> PopoverTileText {
        guard let link = summary.fastestLink,
              let port = ports.first(where: { $0.id == link.portID }) else {
            return PopoverTileText(value: "\u{2014}", detail: "No Data Link", empty: true)
        }
        let detail = link.thunderboltGeneration.map { "\($0.label) \u{00B7} \(port.listLabel)" } ?? port.listLabel
        return PopoverTileText(value: link.speed.label, detail: detail, empty: false)
    }
}
