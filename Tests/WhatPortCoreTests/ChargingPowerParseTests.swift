import Testing
@testable import WhatPortIOKit

// Apple Silicon desktops publish an AppleSmartBattery node with
// ExternalConnected = true and BatteryInstalled = false (233 corpus
// desktops), and so does a MacBook whose battery has failed
// (m4pro_macos26.5_f). The reading is kept, because charger attribution needs
// its telemetry; batteryInstalled tells PortManager there is no charge state.
@Suite struct ChargingPowerParseTests {
    @Test func aMacWithNoBatteryKeepsItsTelemetry() {
        let props: [String: Any] = [
            "ExternalConnected": true, "BatteryInstalled": false,
            "PowerTelemetryData": ["SystemPowerIn": 60_000]
        ]
        let parsed = PowerReader.parseChargingPower(properties: props)
        #expect(parsed?.batteryInstalled == false)
        #expect(parsed?.systemPowerIn == 60_000)
    }

    @Test func aLaptopOnAChargerHasAChargeState() {
        let props: [String: Any] = ["ExternalConnected": true, "BatteryInstalled": true, "IsCharging": true]
        #expect(PowerReader.parseChargingPower(properties: props)?.isCharging == true)
    }

    // Older nodes may not publish BatteryInstalled: keep the charge state.
    @Test func aMissingBatteryInstalledKeyKeepsTheChargeState() {
        let props: [String: Any] = ["ExternalConnected": true, "FullyCharged": true]
        #expect(PowerReader.parseChargingPower(properties: props)?.fullyCharged == true)
        #expect(PowerReader.parseChargingPower(properties: props)?.batteryInstalled == true)
    }
}
