import WhatPortCore

// Splits the popover's ports into connected ones (drawn as full cards) and
// idle ones (grouped as single lines in one card).
struct PortListGroups {
    let active: [PortState]
    let idle: [PortState]

    init(ports: [PortState], lifecyclePhases: [Int: PortLifecyclePhase]) {
        // A lifecycle phase counts as connected: attach signals arrive before
        // the poll flips isActive (same rule PortCardView uses to draw it).
        let isConnected = { (port: PortState) in
            port.isActive || lifecyclePhases[port.id] != nil
        }
        active = ports.filter(isConnected)
        idle = ports.filter { !isConnected($0) }
    }
}
