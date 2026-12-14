import WhatPortCore

// The popover header's subtitle: the Mac's charge state. Live watts are on
// the Power In tile, the graph card and the row pill, so the header no
// longer repeats them.
enum PopoverHeaderStatus {
    // chargingStatus is nil both on a laptop on battery and on a Mac with no
    // battery installed (an Apple Silicon desktop, or a failed battery). The
    // latter is told apart by noBattery (the battery node says so), or by an
    // SMC wall draw at or above the 1 W floor (an unplugged laptop's DC-in
    // rail reads a few milliwatts), and shows its port count instead. A
    // laptop with no charger says "No Charger", as the Power In tile does:
    // true even while it powers a device. Empty until the ports are known.
    static func line(chargingStatus: ChargingStatus?, wallWatts: Double?, noBattery: Bool = false, activePorts: Int, portCount: Int) -> String {
        if let chargingStatus { return label(chargingStatus) }
        guard portCount > 0 else { return "" }
        let isDesktop = noBattery || (wallWatts ?? 0) >= PortListView.minimumWallPowerWatts
        guard isDesktop else { return "No Charger" }
        return "\(activePorts) of \(portCount) Ports Active"
    }

    // Short status phrases, shared with the Power In tile's detail line.
    static func label(_ status: ChargingStatus) -> String {
        switch status {
        case .charging: return "Charging"
        case .fullyCharged: return "Fully Charged"
        case .onHoldForHealth: return "Charging on Hold"
        case .notCharging: return "Not Charging"
        }
    }
}
