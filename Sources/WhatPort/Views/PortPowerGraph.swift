import Foundation
import WhatPortAppKit
import WhatPortCore

// The text of the detail view's power card for one port: the average of
// its last minute of readings in the heading, then Low, Peak and Now.
struct PortPowerGraph {
    let title: String
    let average: String
    let columns: [WhatXGraphColumn]
    let accessibilityLabel: String

    init(history: [PowerSample], nowWatts: Double?, locale: Locale = .current) {
        // The history only grows while the port has a power reading, and is
        // cleared when the port goes idle, so without a reading now (a
        // data-only device) it is older readings, not the last minute.
        let isLive = nowWatts != nil
        title = isLive ? "Power \u{00B7} Last Minute" : "Power \u{00B7} Last Readings"
        let values = history.map(\.watts)
        let averageWatts = values.isEmpty ? 0 : values.reduce(0, +) / Double(values.count)
        let averageText = Self.watts(averageWatts, locale: locale)
        average = "Avg \(averageText)"
        columns = [
            WhatXGraphColumn(label: "Low", value: Self.watts(values.min() ?? 0, locale: locale)),
            WhatXGraphColumn(label: "Peak", value: Self.watts(values.max() ?? 0, locale: locale)),
            // No reading is not a reading of zero.
            WhatXGraphColumn(label: "Now", value: nowWatts.map { Self.watts($0, locale: locale) } ?? "\u{2014}")
        ]
        accessibilityLabel = isLive
            ? "Power over the last minute, average \(averageText)"
            : "Last power readings, average \(averageText)"
    }

    // Two samples are the fewest that draw a line.
    static func isShown(history: [PowerSample]) -> Bool {
        history.count >= 2
    }

    // "0 W" rather than WattsFormat's "0.00 W", as on the popover.
    private static func watts(_ value: Double, locale: Locale) -> String {
        value > 0 ? WattsFormat.string(value, locale: locale) : "0 W"
    }
}
