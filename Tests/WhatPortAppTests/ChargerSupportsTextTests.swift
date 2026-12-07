import Testing
@testable import WhatPort
import WhatPortCore

// The value of the Power card's "Supports" row: the charger's wattage and
// the voltages it offers.
@Suite struct ChargerSupportsTextTests {
    private let menu = [ChargerPDO(voltageMV: 5000, currentMA: 3000), ChargerPDO(voltageMV: 9000, currentMA: 3000), ChargerPDO(voltageMV: 20000, currentMA: 4700)]

    @Test func wattageAndVoltages() {
        #expect(PortDetailView.chargerSupportsText(ChargerInfo(name: "96W", maxWatts: 96, pdos: menu)) == "Up to 96 W (5 V \u{00B7} 9 V \u{00B7} 20 V)")
    }

    @Test func theMenuGivesTheWattageWhenMaxWattsIsUnknown() {
        #expect(PortDetailView.chargerSupportsText(ChargerInfo(name: "pd charger", pdos: menu)) == "Up to 94 W (5 V \u{00B7} 9 V \u{00B7} 20 V)")
    }

    @Test func wattageAloneWithoutAMenu() {
        #expect(PortDetailView.chargerSupportsText(ChargerInfo(name: "96W", maxWatts: 96)) == "Up to 96 W")
    }

    @Test func nothingWithoutWattageOrMenu() {
        #expect(PortDetailView.chargerSupportsText(ChargerInfo(name: "Charger")) == nil)
    }
}

// The Power card's "Charger" row names a generic charger the way the
// popover's Power In tile does.
@Suite struct DetailChargerNameTests {
    @Test func aGenericChargerIsNamedByItsWattage() {
        #expect(PortDetailView.chargerNameText(ChargerInfo(name: "pd charger", maxWatts: 96)) == "96W Charger")
    }

    @Test func aNamedChargerKeepsItsName() {
        #expect(PortDetailView.chargerNameText(ChargerInfo(name: "96W USB-C Power Adapter", maxWatts: 96)) == "96W USB-C Power Adapter")
    }
}
