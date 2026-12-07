import WhatPortCore

// What a port is doing, in a few words: protocol and speed, the lifecycle
// phase, or the charge state. The list row's summary and the detail view's
// header both use it.
enum PortSummaryText {
    static func text(for port: PortState, lifecyclePhase: PortLifecyclePhase? = nil, isCharging: Bool = false, fullyCharged: Bool = false) -> String {
        if let phase = lifecyclePhase {
            switch phase {
            case .detecting: return "Detecting\u{2026}"
            case .negotiating: return "Negotiating\u{2026}"
            }
        }

        guard port.isActive else { return "Idle" }

        if let tb = port.thunderboltLink, port.hasLiveThunderboltLink {
            let lanes = formatLanes(tx: tb.txLanes, rx: tb.rxLanes)
            return "\(tb.generation.label) \(lanes), \(tb.totalGbps) Gbps"
        }

        if port.lane0.transport == .displayPort || port.lane1.transport == .displayPort {
            let dpLive = port.liveTransports.first { $0.kind == .displayPort }
            if let dp = dpLive, !dp.dataRate.isEmpty {
                let lanes = dp.laneCount > 0 ? ", \(dp.laneCount) Lane\(dp.laneCount > 1 ? "s" : "")" : ""
                return "DP Alt-Mode, \(dp.dataRate)\(lanes)"
            }
            let dpLanes = [port.lane0, port.lane1].filter { $0.transport == .displayPort }.count
            return "DP Alt-Mode, \(dpLanes) Lane\(dpLanes > 1 ? "s" : "")"
        }

        if port.lane0.transport == .usb || port.lane1.transport == .usb {
            let usbLive = port.liveTransports.first { $0.kind == .usb }
            if let usb = usbLive, !usb.dataRate.isEmpty {
                return "USB3, \(usb.dataRate)"
            }
            let speed = port.usbSpeed?.label ?? "5 Gbps"
            return "USB3, \(speed)"
        }

        if port.usb2Active {
            return "USB2, 480 Mbps"
        }

        if port.ccConnected {
            if port.primaryProtocol == .charging {
                if fullyCharged { return "Battery Full" }
                if isCharging { return "Charging" }
                return "Charger Connected"
            }
            // CC tripped but no device, protocol, or power: a bare cable is in
            // the port (e.g. the far end was unplugged first). Saying so stops
            // this reading as a stale device connection.
            return "Cable Connected"
        }

        return "Active"
    }

    private static func formatLanes(tx: Int, rx: Int) -> String {
        if tx == rx {
            return tx > 1 ? "Dual-Lane" : "Single-Lane"
        }
        return "\(tx)TX/\(rx)RX"
    }
}
