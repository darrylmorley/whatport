import Foundation
import Testing
@testable import WhatPortCore

// PopoverSummary feeds the popover's tiles and graph card. These pin what it
// derives from the ports and the last minute of power samples.

private func power(_ watts: Double, _ direction: PowerDirection) -> PortPower {
    PortPower(watts: watts, current: 0, voltage: 20000, configuredVoltage: 20000, configuredCurrent: 0, vconnCurrent: 0, direction: direction)
}

private let usbLane = LaneState(transport: .usb, powerLevel: .on, client: nil)
private let tbLane = LaneState(transport: .thunderbolt, powerLevel: .on, client: nil)

private func tbPort(id: Int, generation: TBGeneration, perLane: Int, lanes: Int) -> PortState {
    PortState(
        id: id,
        lane0: tbLane,
        ccConnected: true,
        thunderboltLink: ThunderboltLinkState(generation: generation, perLaneGbps: perLane, txLanes: lanes, rxLanes: lanes)
    )
}

private func at(_ seconds: Double) -> Date {
    Date(timeIntervalSinceReferenceDate: 1_000 + seconds)
}

@Test func popoverSummaryCountsActivePortsInPortOrder() {
    let ports = [
        PortState(id: 1),
        PortState(id: 2, ccConnected: true),
        PortState(id: 4),
        PortState(id: 3, lane0: usbLane)
    ]
    let summary = PopoverSummary(ports: ports, incomingPowerHistory: [])
    #expect(summary.portCount == 4)
    #expect(summary.activePortIDs == [2, 3])
}

@Test func popoverSummaryTotalsPowerByDirection() {
    var charger = PortState(id: 1, ccConnected: true, power: power(46.1, .incoming))
    charger.charger = ChargerInfo(name: "96W USB-C Power Adapter", manufacturer: "Apple Inc.", maxWatts: 96, pdos: [])
    let drive = PortState(id: 2, ccConnected: true, power: power(2.5, .outgoing))
    let hub = PortState(id: 3, ccConnected: true, power: power(4.0, .outgoing))
    let idleZero = PortState(id: 4, ccConnected: true, power: power(0, .outgoing))

    let summary = PopoverSummary(ports: [charger, drive, hub, idleZero], incomingPowerHistory: [])
    #expect(summary.wattsIn == 46.1)
    #expect(summary.wattsOut == 6.5)
    #expect(summary.poweredDeviceCount == 2)
    #expect(summary.chargerName == "96W USB-C Power Adapter")
}

@Test func popoverSummaryNamesTheChargerSupplyingTheMostPower() {
    var small = PortState(id: 1, ccConnected: true, power: power(10, .incoming))
    small.charger = ChargerInfo(name: "30W Charger", manufacturer: "", maxWatts: 30, pdos: [])
    var big = PortState(id: 2, ccConnected: true, power: power(60, .incoming))
    big.charger = ChargerInfo(name: "96W Charger", manufacturer: "", maxWatts: 96, pdos: [])

    #expect(PopoverSummary(ports: [small, big], incomingPowerHistory: []).chargerName == "96W Charger")
    #expect(PopoverSummary(ports: [big, small], incomingPowerHistory: []).chargerName == "96W Charger")
}

@Test func popoverSummaryHasNoChargerWithoutIncomingPower() {
    let summary = PopoverSummary(ports: [PortState(id: 1, ccConnected: true, power: power(3, .outgoing))], incomingPowerHistory: [])
    #expect(summary.chargerName == nil)
    #expect(summary.wattsIn == 0)
}

@Test func popoverSummaryPicksTheFastestLinkAcrossProtocols() {
    let usb = PortState(id: 1, lane0: usbLane, usbSpeed: .superSpeedPlus)
    let thunderbolt = tbPort(id: 2, generation: .tb4, perLane: 20, lanes: 2)

    let summary = PopoverSummary(ports: [usb, thunderbolt], incomingPowerHistory: [])
    #expect(summary.fastestLink?.portID == 2)
    #expect(summary.fastestLink?.speed.label == "40 Gbps")
    #expect(summary.fastestLink?.thunderboltGeneration == .tb4)
}

@Test func popoverSummaryReportsAUSBLinkWithoutAGeneration() {
    let summary = PopoverSummary(ports: [PortState(id: 3, lane0: usbLane, usbSpeed: .superSpeedPlus)], incomingPowerHistory: [])
    #expect(summary.fastestLink?.portID == 3)
    #expect(summary.fastestLink?.thunderboltGeneration == nil)
}

@Test func popoverSummaryHasNoLinkWhenNothingIsLinked() {
    let charger = PortState(id: 1, ccConnected: true, power: power(30, .incoming))
    #expect(PopoverSummary(ports: [charger, PortState(id: 2)], incomingPowerHistory: []).fastestLink == nil)
}

@Test func popoverSummaryTakesTheIncomingSeriesFromTheHistory() {
    let history = [10.0, 30, 20].enumerated().map { PowerSample(timestamp: at(Double($0.offset)), watts: $0.element) }
    let summary = PopoverSummary(ports: [], incomingPowerHistory: history)
    #expect(summary.incomingPowerSeries == [10, 30, 20])
    #expect(summary.incomingPeakWatts == 30)
    #expect(summary.incomingLowWatts == 10)
    #expect(summary.incomingAverageWatts == 20)
    #expect(summary.hasRecentIncomingPower)
}

@Test func popoverSummaryHasAnEmptySeriesWithoutHistory() {
    let summary = PopoverSummary(ports: [], incomingPowerHistory: [])
    #expect(summary.incomingPowerSeries.isEmpty)
    #expect(summary.incomingPeakWatts == 0)
    #expect(summary.incomingLowWatts == 0)
    #expect(summary.incomingAverageWatts == 0)
    #expect(!summary.hasRecentIncomingPower)
}

@Test func popoverSummaryHasNoRecentIncomingPowerWhenTheSeriesIsAllZero() {
    let history = [PowerSample(timestamp: at(0), watts: 0), PowerSample(timestamp: at(1), watts: 0)]
    #expect(!PopoverSummary(ports: [], incomingPowerHistory: history).hasRecentIncomingPower)
}

// Review finding: the name shown is the charger on the port supplying the
// most power. When that port's charger is unidentified, no name is shown
// rather than a smaller charger's.
@Test func popoverSummaryShowsNoChargerNameWhenTheMainSupplyIsUnidentified() {
    let unnamed = PortState(id: 1, ccConnected: true, power: power(60, .incoming))
    var named = PortState(id: 2, ccConnected: true, power: power(15, .incoming))
    named.charger = ChargerInfo(name: "20W Charger")
    #expect(PopoverSummary(ports: [unnamed, named], incomingPowerHistory: []).chargerName == nil)
}

// Review finding: an idle port can keep a stale USB speed; only active
// ports count for the fastest link.
@Test func popoverSummaryIgnoresLinkSpeedOnIdlePorts() {
    let stale = PortState(id: 1, usbSpeed: .superSpeed2x2)
    let live = PortState(id: 2, lane0: usbLane, usbSpeed: .superSpeed)
    #expect(PopoverSummary(ports: [stale, live], incomingPowerHistory: []).fastestLink?.portID == 2)
}

@Test func popoverSummaryReplacesTheGenericChargerName() {
    var port = PortState(id: 1, ccConnected: true, power: power(20, .incoming))
    port.charger = ChargerInfo(name: "pd charger", maxWatts: 45)
    #expect(PopoverSummary(ports: [port], incomingPowerHistory: []).chargerName == "45W Charger")
}
