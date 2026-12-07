import Foundation
import Testing
@testable import WhatPort
import WhatPortCore
import WhatPortAppKit

// The text of the detail view's power card for one port: the average in
// its heading, then Low, Peak and Now under the graph.
@Suite struct PortPowerGraphTests {
    private let english = Locale(identifier: "en_US")

    private func history(_ watts: [Double]) -> [PowerSample] {
        watts.enumerated().map { PowerSample(timestamp: Date(timeIntervalSinceReferenceDate: Double($0.offset)), watts: $0.element) }
    }

    @Test func averageLowPeakAndNow() {
        let graph = PortPowerGraph(history: history([10, 30, 20]), nowWatts: 20, locale: english)
        #expect(graph.average == "Avg 20 W")
        #expect(graph.columns == [
            WhatXGraphColumn(label: "Low", value: "10 W"),
            WhatXGraphColumn(label: "Peak", value: "30 W"),
            WhatXGraphColumn(label: "Now", value: "20 W")
        ])
    }

    // No reading is not a reading of zero.
    @Test func noReadingNowIsADash() {
        let graph = PortPowerGraph(history: history([0, 5]), nowWatts: nil, locale: english)
        #expect(graph.columns.first == WhatXGraphColumn(label: "Low", value: "0 W"))
        #expect(graph.columns.last == WhatXGraphColumn(label: "Now", value: "\u{2014}"))
    }

    @Test func shownFromTwoSamples() {
        #expect(!PortPowerGraph.isShown(history: history([5])))
        #expect(PortPowerGraph.isShown(history: history([5, 6])))
    }

    // Review findings: a port's history only grows while it has a power
    // reading, and clears only when the port goes idle, so an active port
    // with no reading now (a data-only device) may show old readings. The
    // heading and spoken label must not claim the last minute then.
    @Test func withoutAReadingNowTheCardSaysLastReadings() {
        let live = PortPowerGraph(history: history([5, 6]), nowWatts: 6, locale: english)
        #expect(live.title == "Power \u{00B7} Last Minute")
        #expect(live.accessibilityLabel == "Power over the last minute, average 5.5 W")
        let stale = PortPowerGraph(history: history([5, 6]), nowWatts: nil, locale: english)
        #expect(stale.title == "Power \u{00B7} Last Readings")
        #expect(stale.accessibilityLabel == "Last power readings, average 5.5 W")
    }
}
