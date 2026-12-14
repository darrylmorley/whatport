import Testing
@testable import WhatPort
import WhatPortCore

// The popover header's subtitle: the Mac's charge state. chargingStatus is
// nil both on a laptop on battery and on a Mac with no battery installed;
// the latter is told apart by noBattery or an SMC wall draw of 1 W or more.
@Suite struct PopoverHeaderStatusTests {
    @Test func aChargerShowsTheChargeState() {
        #expect(PopoverHeaderStatus.line(chargingStatus: .charging, wallWatts: 30, activePorts: 1, portCount: 4) == "Charging")
        #expect(PopoverHeaderStatus.line(chargingStatus: .fullyCharged, wallWatts: nil, activePorts: 1, portCount: 4) == "Fully Charged")
        #expect(PopoverHeaderStatus.line(chargingStatus: .onHoldForHealth, wallWatts: nil, activePorts: 1, portCount: 4) == "Charging on Hold")
        #expect(PopoverHeaderStatus.line(chargingStatus: .notCharging, wallWatts: nil, activePorts: 1, portCount: 4) == "Not Charging")
    }

    @Test func aLaptopOnBatteryHasNoCharger() {
        #expect(PopoverHeaderStatus.line(chargingStatus: nil, wallWatts: nil, activePorts: 0, portCount: 4) == "No Charger")
        // Unplugged, the SMC DC-in rail reads a few milliwatts.
        #expect(PopoverHeaderStatus.line(chargingStatus: nil, wallWatts: 0.004, activePorts: 2, portCount: 4) == "No Charger")
    }

    @Test func aDesktopShowsItsActivePorts() {
        #expect(PopoverHeaderStatus.line(chargingStatus: nil, wallWatts: 24, activePorts: 2, portCount: 6) == "2 of 6 Ports Active")
    }

    // A Mac known to have no battery (a desktop, or a failed battery) keeps
    // the port count when the SMC rails read 0 for a poll (USB-PD
    // negotiation, wake).
    @Test func aMacWithNoBatteryShowsItsPortsWithoutAWallReading() {
        #expect(PopoverHeaderStatus.line(chargingStatus: nil, wallWatts: 0, noBattery: true, activePorts: 1, portCount: 3) == "1 of 3 Ports Active")
    }

    // Review finding: before the first snapshot there are no ports and no
    // charging status; the header shows nothing rather than a guess.
    @Test func nothingShowsBeforeThePortsAreKnown() {
        #expect(PopoverHeaderStatus.line(chargingStatus: nil, wallWatts: nil, activePorts: 0, portCount: 0) == "")
        #expect(PopoverHeaderStatus.line(chargingStatus: nil, wallWatts: 24, activePorts: 0, portCount: 0) == "")
    }
}
