import Foundation
import Testing
@testable import WhatPort
import WhatPortCore

// The text of the popover's "Power In · Last Minute" card.

private let english = Locale(identifier: "en_US")

private func history(_ watts: [Double]) -> [PowerSample] {
    watts.enumerated().map { PowerSample(timestamp: Date(timeIntervalSinceReferenceDate: Double($0.offset)), watts: $0.element) }
}

private func summary(wattsIn: Double, wattsOut: Double = 0, history watts: [Double]) -> PopoverSummary {
    var ports: [PortState] = []
    if wattsIn > 0 {
        ports.append(PortState(id: 1, ccConnected: true, power: PortPower(watts: wattsIn, current: 0, voltage: 20000, configuredVoltage: 20000, configuredCurrent: 0, vconnCurrent: 0, direction: .incoming)))
    }
    if wattsOut > 0 {
        ports.append(PortState(id: 2, ccConnected: true, power: PortPower(watts: wattsOut, current: 0, voltage: 5000, configuredVoltage: 5000, configuredCurrent: 0, vconnCurrent: 0, direction: .outgoing)))
    }
    return PopoverSummary(ports: ports, incomingPowerHistory: history(watts))
}

@Test func powerGraphShowsTheAverageAndLowPeakOut() {
    let graph = PopoverPowerGraph(summary(wattsIn: 46.1, wattsOut: 2.5, history: [40, 52, 46.1]), locale: english)
    #expect(graph.average == "Avg 46 W")
    #expect(graph.columns == [
        PopoverPowerGraph.Column(label: "Low", value: "40 W"),
        PopoverPowerGraph.Column(label: "Peak", value: "52 W"),
        PopoverPowerGraph.Column(label: "Out", value: "2.5 W")
    ])
}

// Low is the minimum of the whole series: a poll with no power in counts.
@Test func powerGraphLowIncludesZeroPolls() {
    let graph = PopoverPowerGraph(summary(wattsIn: 30, history: [30, 0, 30]), locale: english)
    #expect(graph.columns.first == PopoverPowerGraph.Column(label: "Low", value: "0 W"))
}

@Test func powerGraphShowsZeroOutWhenNothingIsPowered() {
    let graph = PopoverPowerGraph(summary(wattsIn: 30, history: [30, 30]), locale: english)
    #expect(graph.columns.last == PopoverPowerGraph.Column(label: "Out", value: "0 W"))
}

@Test func powerGraphIsShownOnlyAfterRecentPowerIn() {
    #expect(PopoverPowerGraph.isShown(summary(wattsIn: 0, history: [0, 0, 0])) == false)
    #expect(PopoverPowerGraph.isShown(summary(wattsIn: 0, history: [])) == false)
    // Unplugged a few seconds ago: still shown, the line falls to zero.
    #expect(PopoverPowerGraph.isShown(summary(wattsIn: 0, history: [30, 30, 0])) == true)
}

@Test func powerGraphSpeaksTheAverage() {
    let graph = PopoverPowerGraph(summary(wattsIn: 20, history: [10, 30]), locale: english)
    #expect(graph.accessibilityLabel == "Power in over the last minute, average 20 W")
}

// Review finding: one sample draws no line, so the card waits for two.
@Test func powerGraphNeedsTwoSamples() {
    #expect(PopoverPowerGraph.isShown(summary(wattsIn: 30, history: [30])) == false)
}
