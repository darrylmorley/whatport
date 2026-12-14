import Foundation
import Testing
@testable import WhatPort
import WhatPortCore

// The text on the popover's four tiles, with and without a reading.

private let english = Locale(identifier: "en_US")

private func power(_ watts: Double, _ direction: PowerDirection) -> PortPower {
    PortPower(watts: watts, current: 0, voltage: 20000, configuredVoltage: 20000, configuredCurrent: 0, vconnCurrent: 0, direction: direction)
}

private func summary(_ ports: [PortState]) -> PopoverSummary {
    PopoverSummary(ports: ports, incomingPowerHistory: [])
}

private let usbLane = LaneState(transport: .usb, powerLevel: .on, client: nil)

@Test func powerInTileNamesTheCharger() {
    var port = PortState(id: 2, ccConnected: true, power: power(46.1, .incoming))
    port.charger = ChargerInfo(name: "96W USB-C Power Adapter")
    let tile = PopoverTiles.powerIn(summary([port]), chargingStatus: .charging, locale: english)
    #expect(tile == PopoverTileText(value: "46.1 W", detail: "96W USB-C Power Adapter", empty: false))
}

@Test func powerInTileFallsBackToTheChargingStatus() {
    let port = PortState(id: 2, ccConnected: true, power: power(30, .incoming))
    #expect(PopoverTiles.powerIn(summary([port]), chargingStatus: .fullyCharged, locale: english).detail == "Fully Charged")
    #expect(PopoverTiles.powerIn(summary([port]), chargingStatus: .onHoldForHealth, locale: english).detail == "Charging on Hold")
    #expect(PopoverTiles.powerIn(summary([port]), chargingStatus: .notCharging, locale: english).detail == "Not Charging")
    #expect(PopoverTiles.powerIn(summary([port]), chargingStatus: nil, locale: english).detail == "Charger Connected")
}

// A connected charger can read 0 W (a full battery, or no SMC reading):
// the charge state says a charger is there, so the tile must not say
// "No Charger".
// With a charge state but no port holding a reading, the Mac may be taking
// power the app could not attribute: no number, not "0 W".
@Test func powerInTileShowsADashWithAChargeStateAndNoReading() {
    let tile = PopoverTiles.powerIn(summary([PortState(id: 1, ccConnected: true)]), chargingStatus: .charging, locale: english)
    #expect(tile == PopoverTileText(value: "\u{2014}", detail: "Charging", empty: false))
}

// A desktop Mac has no charge state; its wall draw is its power in.
@Test func powerInTileShowsADesktopsWallDraw() {
    let tile = PopoverTiles.powerIn(summary([PortState(id: 1)]), chargingStatus: nil, wallWatts: 142, locale: english)
    #expect(tile == PopoverTileText(value: "142 W", detail: "From Wall", empty: false))
}

// A charge state with no port reading: the wall draw the SMC measures is
// shown rather than hidden behind a dash.
@Test func powerInTileShowsTheWallDrawWhenNoPortHasAReading() {
    let tile = PopoverTiles.powerIn(summary([PortState(id: 1, ccConnected: true)]), chargingStatus: .fullyCharged, wallWatts: 30.5, locale: english)
    #expect(tile == PopoverTileText(value: "30.5 W", detail: "Fully Charged", empty: false))
}

// "From Wall" is for a Mac with no charge state and no port reading; a
// port reading wins for that poll.
@Test func powerInTileKeepsAPortReadingOverTheWallDraw() {
    let port = PortState(id: 2, ccConnected: true, power: power(0, .incoming))
    let tile = PopoverTiles.powerIn(summary([port]), chargingStatus: nil, wallWatts: 60, locale: english)
    #expect(tile.detail != "From Wall")
}

// A Mac with no battery whose SMC rails read 0 for a poll: the wall draw is
// unknown, not absent.
@Test func powerInTileShowsADashForANoBatteryMacWithoutAWallReading() {
    let tile = PopoverTiles.powerIn(summary([PortState(id: 1)]), chargingStatus: nil, wallWatts: 0, noBattery: true, locale: english)
    #expect(tile == PopoverTileText(value: "\u{2014}", detail: "From Wall", empty: false))
}

// An unplugged laptop's DC-in rail reads a few milliwatts: not a desktop.
@Test func powerInTileIgnoresATinyWallReading() {
    let tile = PopoverTiles.powerIn(summary([PortState(id: 1)]), chargingStatus: nil, wallWatts: 0.01, locale: english)
    #expect(tile.detail == "No Charger")
}

// A USB-C charger with a contract can read 0 W: the tile names it.
@Test func powerInTileNamesAChargerAtZeroWatts() {
    var port = PortState(id: 2, ccConnected: true, power: power(0, .incoming))
    port.charger = ChargerInfo(name: "96W USB-C Power Adapter")
    let tile = PopoverTiles.powerIn(summary([port]), chargingStatus: .fullyCharged, locale: english)
    #expect(tile == PopoverTileText(value: "0 W", detail: "96W USB-C Power Adapter", empty: false))
}

@Test func powerInTileIsEmptyWithoutACharger() {
    let tile = PopoverTiles.powerIn(summary([PortState(id: 1)]), chargingStatus: nil, locale: english)
    #expect(tile == PopoverTileText(value: "0 W", detail: "No Charger", empty: true))
}

@Test func powerOutTileCountsPoweredDevices() {
    let one = PopoverTiles.powerOut(summary([PortState(id: 1, ccConnected: true, power: power(2.5, .outgoing))]), locale: english)
    #expect(one == PopoverTileText(value: "2.5 W", detail: "To 1 Device", empty: false))

    let two = PopoverTiles.powerOut(summary([
        PortState(id: 1, ccConnected: true, power: power(2.5, .outgoing)),
        PortState(id: 2, ccConnected: true, power: power(4.5, .outgoing))
    ]), locale: english)
    #expect(two.detail == "To 2 Devices")
    #expect(two.value == "7 W")
}

@Test func powerOutTileIsEmptyWhenNothingIsPowered() {
    let tile = PopoverTiles.powerOut(summary([PortState(id: 1)]), locale: english)
    #expect(tile == PopoverTileText(value: "0 W", detail: "Nothing Powered", empty: true))
}

@Test func activePortsTileListsTheActivePorts() {
    let ports = [
        PortState(id: 1),
        PortState(id: 2, ccConnected: true),
        PortState(id: 4),
        PortState(id: 100, portType: .magSafe, ccConnected: true)
    ]
    let tile = PopoverTiles.activePorts(summary(ports), ports: ports)
    #expect(tile == PopoverTileText(value: "2 of 4", detail: "Port 2, MagSafe", empty: false))
}

@Test func activePortsTileIsEmptyWhenNothingIsConnected() {
    let ports = [PortState(id: 1), PortState(id: 2)]
    #expect(PopoverTiles.activePorts(summary(ports), ports: ports) == PopoverTileText(value: "0 of 2", detail: "Nothing Connected", empty: true))
}

@Test func fastestLinkTileShowsTheThunderboltGeneration() {
    let port = PortState(
        id: 2,
        lane0: LaneState(transport: .thunderbolt, powerLevel: .on, client: nil),
        ccConnected: true,
        thunderboltLink: ThunderboltLinkState(generation: .tb4, perLaneGbps: 20, txLanes: 2, rxLanes: 2)
    )
    #expect(PopoverTiles.fastestLink(summary([port]), ports: [port]) == PopoverTileText(value: "40 Gbps", detail: "TB4 · Port 2", empty: false))
}

@Test func fastestLinkTileShowsJustThePortForOtherLinks() {
    let port = PortState(id: 3, lane0: usbLane, usbSpeed: .superSpeedPlus)
    let tile = PopoverTiles.fastestLink(summary([port]), ports: [port])
    #expect(tile.detail == "Port 3")
    #expect(!tile.empty)
}

@Test func fastestLinkTileIsEmptyWithoutADataLink() {
    #expect(PopoverTiles.fastestLink(summary([PortState(id: 1)]), ports: [PortState(id: 1)]) == PopoverTileText(value: "\u{2014}", detail: "No Data Link", empty: true))
}

// Review finding: four names don't fit the one-line detail of a half-width
// tile; past two, the rest are counted.
@Test func activePortsTileCountsPortsPastTheFirstTwo() {
    let ports = [1, 2, 3, 4].map { PortState(id: $0, ccConnected: true) }
    #expect(PopoverTiles.activePorts(summary(ports), ports: ports).detail == "Port 1, Port 2 +2")
}
