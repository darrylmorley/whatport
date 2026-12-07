import Foundation
import WhatPortAppKit
import WhatPortCore

// The text of the popover's "Power In · Last Minute" card: the average in
// its heading and three columns under the graph.
struct PopoverPowerGraph {
    typealias Column = WhatXGraphColumn

    let average: String
    let columns: [Column]
    let accessibilityLabel: String

    // Low and Peak of the same series as the average (Low includes polls
    // with no power in), then the power going out to devices now. The live
    // power-in figure is on the Power In tile.
    init(_ summary: PopoverSummary, locale: Locale = .current) {
        let averageWatts = WattsFormat.string(summary.incomingAverageWatts, locale: locale)
        average = "Avg \(averageWatts)"
        columns = [
            Column(label: "Low", value: Self.watts(summary.incomingLowWatts, locale: locale)),
            Column(label: "Peak", value: Self.watts(summary.incomingPeakWatts, locale: locale)),
            Column(label: "Out", value: Self.watts(summary.wattsOut, locale: locale))
        ]
        accessibilityLabel = "Power in over the last minute, average \(averageWatts)"
    }

    // "0 W" rather than WattsFormat's "0.00 W", as on the tiles.
    private static func watts(_ value: Double, locale: Locale) -> String {
        value > 0 ? WattsFormat.string(value, locale: locale) : "0 W"
    }

    // Hidden when no power came in during the last minute, so a Mac on
    // battery with nothing plugged in shows no empty graph; and until there
    // are two samples, the fewest that draw a line.
    static func isShown(_ summary: PopoverSummary) -> Bool {
        summary.incomingPowerSeries.count >= 2 && summary.hasRecentIncomingPower
    }
}
