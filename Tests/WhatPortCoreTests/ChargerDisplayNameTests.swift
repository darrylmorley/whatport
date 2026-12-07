import Testing
@testable import WhatPortCore

// The charger name the popover's Power In tile shows. Third-party chargers
// often report only the generic "pd charger"; that is replaced with the
// charger's wattage, or "USB-C Charger" when the wattage is unknown.
@Suite struct ChargerDisplayNameTests {
    @Test func aRealNamePassesThrough() {
        #expect(ChargerDisplayName.name(for: ChargerInfo(name: "96W USB-C Power Adapter", maxWatts: 96)) == "96W USB-C Power Adapter")
    }

    @Test func theGenericNameBecomesTheWattage() {
        #expect(ChargerDisplayName.name(for: ChargerInfo(name: "pd charger", maxWatts: 65)) == "65W Charger")
        // PortManager's own fallback spells it "PD charger".
        #expect(ChargerDisplayName.name(for: ChargerInfo(name: "PD charger", maxWatts: 30)) == "30W Charger")
    }

    @Test func theGenericNameUsesTheAdvertisedMenuWhenMaxWattsIsUnknown() {
        let pdos = [ChargerPDO(voltageMV: 5000, currentMA: 3000), ChargerPDO(voltageMV: 20000, currentMA: 3000)]
        #expect(ChargerDisplayName.name(for: ChargerInfo(name: "pd charger", maxWatts: 0, pdos: pdos)) == "60W Charger")
    }

    @Test func theGenericNameWithNoWattageIsAUSBCCharger() {
        #expect(ChargerDisplayName.name(for: ChargerInfo(name: "pd charger")) == "USB-C Charger")
    }
}
