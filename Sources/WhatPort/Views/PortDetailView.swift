import SwiftUI
import WhatPortCore
import WhatPortAppKit

struct PortDetailView: View {
    @Environment(\.fontScale) private var fontScale
    let port: PortState
    let powerHistory: [PowerSample]
    let powerMeteringAvailable: Bool
    var isCharging: Bool = false
    var fullyCharged: Bool = false
    // System-level charging status (nil unless a charger is connected). Shown
    // on the charger port to answer "why isn't my Mac charging?".
    var chargingStatus: ChargingStatus? = nil
    // Lifetime counts the user has acknowledged (Pro "Reset Health Counters"),
    // subtracted from the health badge so it agrees with the Flight Recorder.
    var acknowledged: AcknowledgedCounters? = nil
    // True when the port roster came from Thunderbolt socket IDs alone, with
    // no HPM port-controller layer (Intel, or an Apple Silicon Mac without
    // one). Lane state (laneInfoSection) comes from the PHY, which doesn't
    // exist on those machines either, so showing "Idle" there would be a
    // false claim rather than an honestly unknown one. Defaults to false so
    // other call sites keep compiling.
    var reducedDetail: Bool = false
    // "Detecting…" / "Negotiating…" while the port connects, as in the list.
    var lifecyclePhase: PortLifecyclePhase? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: WhatXMetrics.cardSpacing) {
                portHeader
                    .padding(.bottom, 2)
                cardContent
            }
            .padding(WhatXMetrics.panelPadding)
        }
    }

    // MARK: - Port Identity Header

    // The device name with the list row's second line under it ("Port 2 ·
    // 40 Gbps"), or the port's own name with what it is doing.
    private var portHeader: some View {
        HStack(alignment: .center, spacing: 10) {
            WhatXIconTile(
                systemImage: port.primaryProtocol.symbolName,
                foreground: port.primaryProtocol.accentColor,
                tint: port.primaryProtocol.tintColor
            )
            VStack(alignment: .leading, spacing: 1) {
                Text(headerText.title)
                    .whatXFont(.title)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                // Two lines: an unnamed port's subtitle is the full summary
                // ("DP Alt-Mode, 8.1 Gbps (HBR3), 4 Lanes").
                if let subtitle = Self.headerSubtitle(headerText.subtitle, chipLabel: protocolChipLabel) {
                    Text(subtitle)
                        .whatXFont(.detail)
                        .foregroundStyle(WhatXColor.text2)
                        .monospacedDigit()
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 8)
            protocolChip
                .fixedSize()
        }
        .padding(.horizontal, 2)
    }

    private var headerText: PortRowText {
        Self.headerText(for: port, lifecyclePhase: lifecyclePhase, isCharging: isCharging, fullyCharged: fullyCharged)
    }

    nonisolated static func headerText(for port: PortState, lifecyclePhase: PortLifecyclePhase?, isCharging: Bool, fullyCharged: Bool) -> PortRowText {
        PortRowText.detailHeader(
            deviceName: port.deviceName,
            isActive: port.isActive,
            isConnecting: lifecyclePhase != nil,
            portLabel: port.listLabel,
            speed: port.linkSpeed?.label,
            summary: PortSummaryText.text(for: port, lifecyclePhase: lifecyclePhase, isCharging: isCharging, fullyCharged: fullyCharged)
        )
    }

    // An idle or charging port's summary is the pill's own word.
    nonisolated static func headerSubtitle(_ subtitle: String, chipLabel: String) -> String? {
        subtitle == chipLabel ? nil : subtitle
    }

    private var protocolChip: some View {
        WhatXPill(
            protocolChipLabel,
            foreground: port.primaryProtocol.accentColor,
            tint: port.primaryProtocol.tintColor
        )
    }

    private var protocolChipLabel: String {
        switch port.primaryProtocol {
        case .thunderbolt: return "Thunderbolt"
        case .displayPort:  return "DisplayPort"
        case .usbOnly:      return "USB"
        case .charging:     return "Charging"
        case .idle:         return "Idle"
        }
    }

    // MARK: - Card Content (protocol-specific ordering)

    @ViewBuilder
    private var cardContent: some View {
        switch port.primaryProtocol {
        case .charging:
            powerSection
            if PortPowerGraph.isShown(history: powerHistory) {
                powerChart
            }
            if port.portType != .magSafe {
                connectionsCard
                // Lane state comes from the PHY; without one (reduced-detail
                // machines) "Idle" would be a false claim, not an honestly
                // unknown one, so the whole card is skipped rather than shown
                // with a guessed state.
                if !reducedDetail {
                    laneInfoSection
                }
                if let cap = port.thunderboltCapability {
                    thunderboltSection(capability: cap, link: port.thunderboltLink)
                }
                if let cable = port.cable {
                    cableSection(cable)
                }
            }

        case .usbOnly:
            if let device = port.usbDevice {
                deviceCardGroup(device)
            }
            connectionsCard
            if !reducedDetail {
                laneInfoSection
            }
            if let cap = port.thunderboltCapability {
                thunderboltSection(capability: cap, link: port.thunderboltLink)
            }
            if let cable = port.cable {
                cableSection(cable)
            }
            powerSection
            if PortPowerGraph.isShown(history: powerHistory) {
                powerChart
            }

        case .thunderbolt:
            if let device = port.usbDevice {
                deviceCardGroup(device)
            } else if port.displayWidth > 0 && port.displayHeight > 0 {
                // Display with no USB device (e.g. a pure DP monitor): the
                // resolution still gets a card rather than floating loose.
                WhatXGroupedCard("Display") { displayResolutionRow }
            }
            if dpTransport != nil || !port.dpTunnelLinkRate.isEmpty {
                displaySection(dpTransport)
            }
            connectionsCard
            if let cap = port.thunderboltCapability {
                thunderboltSection(capability: cap, link: port.thunderboltLink)
            }
            if !reducedDetail {
                laneInfoSection
            }
            if let cable = port.cable {
                cableSection(cable)
            }
            powerSection
            if PortPowerGraph.isShown(history: powerHistory) {
                powerChart
            }

        case .displayPort:
            if let device = port.usbDevice {
                deviceCardGroup(device)
            } else if port.displayWidth > 0 && port.displayHeight > 0 {
                WhatXGroupedCard("Display") { displayResolutionRow }
            }
            if dpTransport != nil || !port.dpTunnelLinkRate.isEmpty {
                displaySection(dpTransport)
            }
            connectionsCard
            if !reducedDetail {
                laneInfoSection
            }
            if let cap = port.thunderboltCapability {
                thunderboltSection(capability: cap, link: port.thunderboltLink)
            }
            if let cable = port.cable {
                cableSection(cable)
            }
            powerSection
            if PortPowerGraph.isShown(history: powerHistory) {
                powerChart
            }

        case .idle:
            connectionsCard
            if !reducedDetail {
                laneInfoSection
            }
            if let cap = port.thunderboltCapability {
                thunderboltSection(capability: cap, link: port.thunderboltLink)
            }
            powerSection
            if PortPowerGraph.isShown(history: powerHistory) {
                powerChart
            }
        }
    }

    // The device card plus any plugin device-tree cards, as one group. Calls
    // every registered builder exactly once per body evaluation and shares
    // that one result between the "+N more" gate (deviceSection) and the
    // cards themselves, so the two decisions can never disagree about
    // whether a plugin actually had something to show for this port.
    //
    // Builders run here, inside body, rather than being cached across
    // evaluations: PluginRegistry's builder reads LicenceManager.shared
    // .isUnlocked (an @Observable property), so recomputing on every body
    // evaluation is what lets an in-progress unlock replace the "+N more"
    // line with the tree live, without the user needing to reopen the card.
    //
    // Each card owns its own chrome and is only ever present here because
    // its builder had something to show, so this stays unwrapped rather
    // than going inside a WhatXGroupedCard (which would draw a visible
    // empty box around nothing).
    @ViewBuilder
    private func deviceCardGroup(_ device: USBDeviceInfo) -> some View {
        let pluginCards = PluginRegistry.shared.deviceTreeBuilders.compactMap { $0(port) }
        deviceSection(device, pluginCardsEmpty: pluginCards.isEmpty)
        ForEach(Array(pluginCards.enumerated()), id: \.offset) { _, card in
            card
        }
    }

    // MARK: - Device

    private func deviceSection(_ device: USBDeviceInfo, pluginCardsEmpty: Bool) -> some View {
        WhatXGroupedCard("Device") {
            WhatXLabelRow("Name", value: device.productName)
            if !device.vendorName.isEmpty {
                WhatXLabelRow("Maker", value: device.vendorName)
            }
            if let speed = device.speed {
                WhatXLabelRow("Speed", value: speed.label)
            }
            if !device.usbVersion.isEmpty {
                WhatXLabelRow("Version", value: device.usbVersion)
            }
            if let deviceClass = device.deviceClass {
                WhatXLabelRow("Type", value: deviceClass.label)
            }
            if device.currentDraw > 0 {
                WhatXLabelRow("Power Draw", value: "\(device.currentDraw) mA")
            }
            displayResolutionRow
            if let serial = device.serialNumber {
                WhatXLabelRow("Serial", value: serial, color: WhatXColor.text2, monospaced: true)
            }

            // A live TB link enumerates its own USB2 companion endpoint (or a
            // dock's USB2 billboard device) alongside the tunnelled data path.
            // Without this note the 480 Mbps shown above reads as the whole
            // connection's speed, when the real data runs over the Thunderbolt
            // card below. The wording stays device-agnostic on purpose: the
            // shown device can also be a genuine USB2 peripheral behind a
            // dock's hub, and the sentence must stay true in that case too.
            // Layout: hasLiveThunderboltLink forces primaryProtocol to
            // .thunderbolt, whose branch is the only one rendering both cards,
            // with thunderboltSection after deviceSection. If that ordering
            // ever changes, "below" here is wrong.
            if Self.isUSB2SpeedOnLiveThunderboltLink(speed: device.speed, hasLiveThunderboltLink: port.hasLiveThunderboltLink) {
                WhatXCardNote("This is the device's own USB speed, not the connection's. Data runs over the Thunderbolt link below.")
            }

            // Free-tier count of the devices behind this one. Hidden when a
            // plugin actually rendered a device-tree card for this port: that
            // card renders right below and spells the same devices out, so
            // the count would just repeat them. Driven by the caller's own
            // builder output (pluginCardsEmpty), not by whether a builder is
            // merely registered, so a locked user (whose builder returns nil)
            // still sees the count instead of neither.
            if port.additionalDeviceCount > 0, pluginCardsEmpty {
                WhatXCardNote(Self.additionalDeviceLabel(count: port.additionalDeviceCount))
            }
        }
    }

    // The count already excludes hubs (PortState.additionalDeviceCount).
    static func additionalDeviceLabel(count: Int) -> String {
        "+\(count) More"
    }

    // True when the enumerated USB device is USB2-speed (<= 480 Mbps) while
    // the port has a live Thunderbolt link. Usually that device is the link's
    // own companion endpoint or a dock's billboard device, but it can be a
    // genuine USB2 peripheral behind a dock's hub; either way the port's
    // data path is the Thunderbolt link, not this device's 480 Mbps. Keyed
    // off speed rather than device identity so any dock exhibiting the same
    // pattern is covered automatically.
    static func isUSB2SpeedOnLiveThunderboltLink(speed: USBSpeed?, hasLiveThunderboltLink: Bool) -> Bool {
        guard hasLiveThunderboltLink, let speed else { return false }
        switch speed {
        case .lowSpeed, .fullSpeed, .highSpeed: return true
        case .superSpeed, .superSpeedPlus, .superSpeed2x2: return false
        }
    }

    // MARK: - Display Resolution

    @ViewBuilder
    private var displayResolutionRow: some View {
        if port.displayWidth > 0 && port.displayHeight > 0 {
            WhatXLabelRow("Native Resolution", value: "\(port.displayWidth) x \(port.displayHeight)")
        }
    }

    // The live DisplayPort link on this port, if a display is connected.
    private var dpTransport: LiveTransport? {
        port.liveTransports.first { $0.kind == .displayPort }
    }

    // Link-level display detail: how the picture actually gets to the screen.
    // Answers "is my display running at full quality?" - link rate, lane
    // allocation, native vs tunnelled, daisy-chained displays, and any
    // converter chip (MST hub / HDMI) in the path.
    //
    // dp is nil when there is no live DisplayPort transport node yet but the
    // PHY still reports a tunnelled link rate (dpTunnelLinkRate) -- the
    // caller only builds this card when at least one of the two is present,
    // so the row-level fallback below always has something to show.
    @ViewBuilder
    private func displaySection(_ dp: LiveTransport?) -> some View {
        let linkRate = Self.displayLinkRateText(liveDataRate: dp?.dataRate ?? "", dpTunnelLinkRate: port.dpTunnelLinkRate)

        WhatXGroupedCard("Display Link") {
            if !linkRate.isEmpty {
                WhatXLabelRow("Link Rate", value: linkRate)
            }
            if let dp, dp.maxLaneCount > 0 {
                WhatXLabelRow("Lanes", value: "\(dp.laneCount) of \(dp.maxLaneCount)")
            }
            // dpTunnelLinkRate only ever comes from a DP link tunnelled
            // over CIO, so the no-live-transport case is tunnelled by
            // definition -- the "?? true" default only applies then.
            WhatXLabelRow("Connection", value: (dp?.tunneled ?? true) ? "Tunnelled (Thunderbolt)" : "Native DP Alt Mode")

            // Only when there is something extra to say (multiple displays,
            // a converter, or an MST hub in the chain). These all come from
            // the live transport node, so there is nothing to show here in
            // the no-live-transport fallback case.
            if let dp, dp.sinkCount > 1 {
                WhatXLabelRow("Displays", value: "\(dp.sinkCount)")
            }
            if let dp, !dp.dfpType.isEmpty {
                WhatXLabelRow("Converts To", value: dp.dfpType)
            }
            if let dp, !dp.branchDevice.isEmpty {
                WhatXLabelRow("Via", value: dp.branchDevice)
            }
        }
    }

    // Which link-rate string the display card should show: the live DP
    // transport's data rate when present (already formatted, e.g. "10
    // Gbps"), else the PHY tunnel fallback (raw, e.g. "5.40Gbps/lane
    // (HBR2)", reformatted via LaneBar.formatDPLinkRate), else empty when
    // neither source has anything. Pulled out of displaySection so the
    // decision is a single pure function instead of buried in the view body.
    static func displayLinkRateText(liveDataRate: String, dpTunnelLinkRate: String) -> String {
        if !liveDataRate.isEmpty { return liveDataRate }
        if !dpTunnelLinkRate.isEmpty { return LaneBar.formatDPLinkRate(dpTunnelLinkRate) }
        return ""
    }

    // MARK: - Connections (provisioned / blocked / tunnelled transports)

    // Self-guarding card so each protocol case can include it with one line.
    @ViewBuilder
    private var connectionsCard: some View {
        if let t = port.transports, t.hasData {
            connectionsSection(t)
        }
    }


    // The authoritative "what is this port actually doing" summary, straight
    // from the port controller. Surfaces a blocked transport (the usual cause
    // of "my dock's USB doesn't work") that the lane bars alone can't explain.
    private func connectionsSection(_ t: PortTransports) -> some View {
        WhatXGroupedCard("Connections") {
            if !t.provisioned.isEmpty {
                WhatXCardRow {
                    transportChips(t.provisioned, color: WhatXColor.green, tint: WhatXColor.greenTint)
                }
            }

            if !t.tunnelProvisioned.isEmpty {
                WhatXCardRow {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Tunnelled Over Thunderbolt")
                            .whatXFont(.small)
                            .foregroundStyle(WhatXColor.text2)
                        transportChips(t.tunnelProvisioned, color: WhatXColor.blue, tint: WhatXColor.blueTint)
                    }
                }
            }

            if !t.unauthorized.isEmpty {
                WhatXCardNote(
                    "\(t.unauthorized.map(Self.transportLabel).joined(separator: ", ")) blocked by macOS. Approve the device in Settings \u{203A} Privacy & Security \u{203A} Allow accessories.",
                    systemImage: "lock.fill",
                    color: WhatXColor.orange
                )
            }
        }
    }

    private func transportChips(_ names: [String], color: Color, tint: Color) -> some View {
        HStack(spacing: 6) {
            ForEach(names, id: \.self) { name in
                WhatXPill(Self.transportLabel(name), foreground: color, tint: tint)
            }
        }
    }

    // Maps IOKit's terse transport names to friendly labels.
    static func transportLabel(_ raw: String) -> String {
        switch raw.uppercased() {
        case "CC": return "Power"
        case "USB2": return "USB 2.0"
        case "USB3": return "USB 3"
        case "DP", "DISPLAYPORT": return "DisplayPort"
        case "CIO", "TBT", "THUNDERBOLT": return "Thunderbolt"
        case "PCIE": return "PCIe"
        default: return raw
        }
    }

    // MARK: - Lanes + Stats (combined)

    private var laneInfoSection: some View {
        WhatXGroupedCard("Link Activity") {
            WhatXCardRow {
                VStack(alignment: .leading, spacing: 4) {
                    LaneBar(
                        label: "Lane 0",
                        state: port.lane0,
                        tbLink: port.thunderboltLink,
                        liveTransports: port.liveTransports,
                        dpLinkRate: port.dpLinkRate
                    )
                    LaneBar(
                        label: "Lane 1",
                        state: port.lane1,
                        tbLink: port.thunderboltLink,
                        liveTransports: port.liveTransports,
                        dpLinkRate: port.dpLinkRate
                    )
                    USB2Bar(active: port.usb2Active)
                }
            }

            if let stats = port.portStats {
                statsRows(stats)
            }

            if let health = port.health {
                WhatXLabelRow("Port Health") { healthBadge(health) }
                if health.liquidDetected {
                    WhatXCardNote(health.mitigationsActive
                        ? "macOS has limited this port to prevent liquid damage. Disconnect and let it dry."
                        : "Liquid detected on this port. Disconnect and let it dry.")
                }
            }
        }
    }

    // Raw, unadjusted lifetime counters from the USB host controller. These can
    // differ from the health badge: the badge reads the HPM overcurrent
    // counter and is adjusted by any acknowledgement, whereas these rows are
    // the factual all-time totals and are shown as-is.
    @ViewBuilder
    private func statsRows(_ stats: PortStatistics) -> some View {
        let errorCount = stats.overcurrentCount + stats.linkErrorCount
            + stats.enumerationFailureCount + stats.addressFailureCount
        WhatXLabelRow("Lifetime Connections", value: "\(stats.connectCount)")
        // Remote wake is a normal event (the device woke the Mac), not a
        // fault, so it gets its own row rather than joining errorSummary.
        if stats.remoteWakeCount > 0 {
            WhatXLabelRow("Remote Wakes", value: "\(stats.remoteWakeCount)")
        }
        WhatXLabelRow("Lifetime Errors", value: errorSummary(stats, total: errorCount), color: errorCount > 0 ? WhatXColor.orange : nil)
    }

    private func errorSummary(_ stats: PortStatistics, total: Int) -> String {
        if total == 0 { return "No Errors" }
        var parts: [String] = []
        if stats.linkErrorCount > 0 {
            parts.append("\(stats.linkErrorCount) Link")
        }
        if stats.overcurrentCount > 0 {
            parts.append("\(stats.overcurrentCount) Overcurrent")
        }
        if stats.enumerationFailureCount > 0 {
            parts.append("\(stats.enumerationFailureCount) Enum")
        }
        if stats.addressFailureCount > 0 {
            parts.append("\(stats.addressFailureCount) Address")
        }
        return parts.joined(separator: ", ") + " error\(total > 1 ? "s" : "")"
    }

    @ViewBuilder
    private func healthBadge(_ health: PortHealth) -> some View {
        // Frequency-aware, matching the Flight Recorder health philosophy: a lone
        // or occasional overcurrent is usually a transient (most often a cable or
        // device, not the port), so it reads as a calm amber note rather than a red
        // alarm. Red is reserved for frequent faults (>=5; chosen for this badge,
        // the Flight Recorder card uses a separate weighted score) that more
        // plausibly point to a real problem. This avoids pushing anyone toward an
        // unnecessary repair over a single counter.
        let (tint, textColor, label): (Color, Color, String) = {
            // Subtract any acknowledged baseline. If the live counter is below it,
            // the controller's counter was reset and the baseline is stale, so show
            // the full count rather than hiding new faults.
            let ackOvercurrents = acknowledged?.overcurrentCount ?? 0
            let overcurrents = health.overcurrentCount < ackOvercurrents
                ? health.overcurrentCount
                : health.overcurrentCount - ackOvercurrents
            let ldcmError = !health.ldcmStatus.isEmpty
                && health.ldcmStatus != "No Error"
                && health.ldcmStatus != acknowledged?.ldcmStatus

            // Liquid is the most serious signal: a wet port can corrode, so it
            // leads, in red, above any counter.
            if health.liquidDetected {
                return (WhatXColor.redTint, WhatXColor.red, "Liquid Detected")
            }
            if ldcmError {
                return (WhatXColor.orangeTint, WhatXColor.orange, health.ldcmStatus)
            }
            if overcurrents >= 5 {
                return (WhatXColor.redTint, WhatXColor.red, "Overcurrent \u{00D7}\(overcurrents)")
            }
            if overcurrents > 0 {
                return (WhatXColor.orangeTint, WhatXColor.orange, "Overcurrent \u{00D7}\(overcurrents)")
            }
            return (WhatXColor.greenTint, WhatXColor.green, "OK")
        }()

        WhatXPill(label, foreground: textColor, tint: tint)
    }

    // MARK: - Power Section

    // Show the system charging status on the port that is the charger (or any
    // port delivering power into the Mac), not on every port's power section.
    private var showsChargingStatus: Bool {
        port.primaryProtocol == .charging || port.power?.direction == .incoming
    }

    private var powerSection: some View {
        WhatXGroupedCard("Power") {
            // Charging and full read in green; the deliberate battery-health
            // hold reads in amber (informational); the generic "not charging"
            // bucket reads neutral, since without a verified reason it may be
            // benign (e.g. just topped off) and amber would over-alarm.
            if let status = chargingStatus, showsChargingStatus {
                WhatXLabelRow("Status", value: chargingStatusText(status), color: chargingStatusColor(status))
            }

            // Names the charger and its full advertised menu, so a 96W brick
            // reads as 96W even when the battery is full and little is drawn.
            if let charger = port.charger {
                WhatXLabelRow("Charger", value: Self.chargerNameText(charger))
                if !charger.manufacturer.isEmpty {
                    WhatXLabelRow("Maker", value: charger.manufacturer)
                }
                if let supports = Self.chargerSupportsText(charger) {
                    WhatXLabelRow("Supports", value: supports)
                }
            }

            if let power = port.power {
                WhatXLabelRow("Now", value: WattsFormat.string(power.watts))
                WhatXLabelRow("Reading", value: "\(formatAmps(power.current)) at \(Self.formatVolts(power.voltage))")
                // The PD contract comes from PowerOutDetails. SMC-only ports
                // (no battery controller) report it as 0, so hide the row
                // rather than show a misleading "0 V / 0 mA".
                if power.configuredVoltage > 0 || power.configuredCurrent > 0 {
                    WhatXLabelRow(
                        "Contract",
                        value: "\(Self.formatVolts(power.configuredVoltage)) / \(formatAmps(power.configuredCurrent))",
                        annotation: power.contractIsEstimated ? "Estimated" : nil,
                        annotationHelp: "This Mac does not publish this port's own contract; based on a live reading attributed to this port"
                    )
                }
                // The current the port supplies over VConn to the cable's
                // e-marker chip. Passive e-marked cables draw it too, so it
                // says nothing about the cable type (that is the Cable card).
                if power.vconnCurrent > 0 {
                    WhatXLabelRow("VConn", value: "\(power.vconnCurrent) mA")
                }
            } else if chargingStatus != nil, showsChargingStatus {
                // The Status row above already explains this port's state
                // (e.g. a charger on hold draws no battery current). Skip the
                // "Not Sourcing Power" fallback so it doesn't contradict it.
                EmptyView()
            } else if !powerMeteringAvailable {
                WhatXCardNote("Per-port power metering not reported on this Mac")
            } else {
                WhatXCardNote("Not Sourcing Power")
            }

            // Pro rows (session energy). Outside the if/else above because the
            // session total still applies during a lull where the port is
            // attached but drawing nothing and `power` is nil. Same reason as
            // deviceCardGroup for running the builders inside body: they read
            // the licence state, so an unlock takes effect without reopening.
            ForEach(
                Array(PluginRegistry.shared.powerRowBuilders.compactMap { $0(port) }.enumerated()),
                id: \.offset
            ) { _, row in
                // Each Pro row brings its own row chrome (WhatXLabelRow).
                row
            }
        }
    }

    private func chargingStatusText(_ status: ChargingStatus) -> String {
        switch status {
        case .charging:        return "Charging"
        case .fullyCharged:    return "Fully Charged"
        case .onHoldForHealth: return "On hold to protect battery health"
        case .notCharging:     return "Plugged In, Not Charging"
        }
    }

    private func chargingStatusColor(_ status: ChargingStatus) -> Color {
        switch status {
        case .charging, .fullyCharged: return WhatXColor.green
        case .onHoldForHealth:         return WhatXColor.orange
        case .notCharging:             return WhatXColor.text2
        }
    }

    // The "Supports" row: "Up to 96 W (5 V · 9 V · 15 V · 20 V)". The
    // wattage comes from the adapter, else the advertised menu; just the
    // wattage when there is no menu, nil when there is nothing to show.
    // The same name as the popover's Power In tile: a generic "pd charger"
    // reads as "96W Charger".
    nonisolated static func chargerNameText(_ charger: ChargerInfo) -> String {
        ChargerDisplayName.name(for: charger)
    }

    nonisolated static func chargerSupportsText(_ charger: ChargerInfo) -> String? {
        let menuWatts = Int((charger.pdos.map(\.watts).max() ?? 0).rounded())
        let watts = charger.maxWatts > 0 ? charger.maxWatts : menuWatts
        let volts = charger.pdos
            .map(\.voltageMV)
            .sorted()
            .reduce(into: [Int]()) { unique, v in if !unique.contains(v) { unique.append(v) } }
            .map(formatVolts)
        let wattage = watts > 0 ? "Up to \(watts) W" : nil
        guard !volts.isEmpty else { return wattage }
        let list = volts.joined(separator: " \u{00B7} ")
        return wattage.map { "\($0) (\(list))" } ?? list
    }

    // Converts millivolts to a human-readable volts string, e.g. 5234 -> "5.2 V", 5000 -> "5 V".
    // The whole-number check runs on the FORMATTED value: 4960 mV formats to
    // "5.0", which must render as "5 V", not "5.0 V".
    nonisolated private static func formatVolts(_ millivolts: Int) -> String {
        "\(WattsFormat.oneDecimalTrimmed(Double(millivolts) / 1000.0)) V"
    }

    // Converts milliamps to a human-readable current string.
    // Under 1000 mA: shows milliamps, e.g. 97 -> "97 mA", 500 -> "500 mA".
    // 1000 mA or more: shows amps with one decimal, dropping a trailing ".0"
    // from the formatted value, e.g. 1500 -> "1.5 A", 2960 -> "3 A".
    private func formatAmps(_ milliamps: Int) -> String {
        if milliamps < 1000 {
            return "\(milliamps) mA"
        }
        return "\(WattsFormat.oneDecimalTrimmed(Double(milliamps) / 1000.0)) A"
    }

    // MARK: - Power Chart

    // This port's last minute of readings, in the popover's graph card. The
    // readings clear when the port goes idle, so the card only shows while
    // a device is connected.
    private var powerChart: some View {
        let graph = PortPowerGraph(history: powerHistory, nowWatts: port.power?.watts)
        return WhatXSparklineCard(
            title: graph.title,
            average: graph.average,
            values: powerHistory.map(\.watts),
            floor: 2,
            line: WhatXColor.blue,
            area: WhatXColor.blueTint,
            columns: graph.columns,
            accessibilityLabel: graph.accessibilityLabel
        )
    }

    // MARK: - Thunderbolt

    private func thunderboltSection(
        capability: ThunderboltCapability,
        link: ThunderboltLinkState?
    ) -> some View {
        WhatXGroupedCard("Thunderbolt") {
            // Name the connected device when its TB controller reports one.
            // Same corroboration as the link row below: a stale registry
            // value can carry a device name for a device that left long ago.
            if let link, port.hasLiveThunderboltLink, let name = tbDeviceLabel(link) {
                WhatXLabelRow("Connected", value: name)
            }

            // Current negotiated link. macOS can leave a stale link trained
            // in the registry long after the device is unplugged (same cause
            // as PortState.primaryProtocol), so only trust it when a lane is
            // actually trained as Thunderbolt; otherwise show no active link.
            if let link, port.hasLiveThunderboltLink {
                let lanes = formatLanes(tx: link.txLanes, rx: link.rxLanes)
                WhatXLabelRow("Current Link", value: "\(link.generation.label), \(lanes), \(link.totalGbps) Gbps")
            } else {
                WhatXLabelRow("Current Link", value: "No Active Link")
            }

            // Port ceiling, regardless of what is currently connected
            ForEach(Self.portSupportsRows(
                generationLabel: capability.maxGeneration.label,
                maxLanes: capability.maxLanes,
                perLaneGbps: capability.maxGeneration.perLaneGbps
            ), id: \.label) { row in
                WhatXLabelRow(row.label, value: row.value)
            }
        }
    }

    // The port's ceiling as two rows ("Up to TB5, Dual-Lane", then "Per
    // Lane: 40 Gbps"), so neither wraps mid-value.
    nonisolated static func portSupportsRows(generationLabel: String, maxLanes: Int, perLaneGbps: Int) -> [(label: String, value: String)] {
        let lanes = maxLanes > 1 ? "Dual-Lane" : "Single-Lane"
        return [
            (label: "Port Supports", value: "Up to \(generationLabel), \(lanes)"),
            (label: "Per Lane", value: "\(perLaneGbps) Gbps")
        ]
    }

    // Combines TB vendor + model into a single label, e.g. "CalDigit TS3 Plus".
    // Returns nil when neither is reported so the row is omitted.
    private func tbDeviceLabel(_ link: ThunderboltLinkState) -> String? {
        let vendor = link.deviceVendor ?? ""
        let model = link.deviceName ?? ""
        let combined = "\(vendor) \(model)".trimmingCharacters(in: .whitespaces)
        return combined.isEmpty ? nil : combined
    }

    private func formatLanes(tx: Int, rx: Int) -> String {
        if tx == rx {
            return tx > 1 ? "Dual-Lane" : "Single-Lane"
        }
        return "\(tx)TX/\(rx)RX"
    }

    // MARK: - Cable

    private func cableSection(_ cable: CableInfo) -> some View {
        WhatXGroupedCard("Cable") {
            WhatXLabelRow("Type", value: cable.productType)
            if cable.pdRevision > 0 {
                WhatXLabelRow("PD Revision", value: "\(cable.pdRevision).0")
            }
        }
    }

}

// MARK: - Lane Bar

struct LaneBar: View {
    @Environment(\.fontScale) private var fontScale
    let label: String
    let state: LaneState
    let tbLink: ThunderboltLinkState?
    var liveTransports: [LiveTransport] = []
    // PHY-derived DP link rate as fallback when no transport state available
    var dpLinkRate: String = ""

    // Live transport data matching this lane's protocol
    private var liveTransport: LiveTransport? {
        liveTransports.first { $0.kind == state.transport }
    }

    // Power level from the PHY updates in real-time as devices
    // sleep/wake. "on" = lane actively carrying data right now.
    private var isLanePowered: Bool {
        state.powerLevel == .on
    }

    // macOS Transport Restriction Mode has blocked data on this lane.
    // The link negotiated a speed but no data flows until the device is
    // authorised (System Settings > Privacy & Security > Allow accessories).
    private var isRestricted: Bool {
        liveTransport?.restricted ?? false
    }

    var body: some View {
        HStack(spacing: 6) {
            // Live power indicator: green dot when powered, dim when sleeping
            Circle()
                .fill(powerIndicatorColor)
                .frame(width: 6, height: 6)

            Text(label)
                .whatXFont(.detail, design: .monospaced)
                .foregroundStyle(WhatXColor.text2)
                .frame(width: 54 * fontScale, alignment: .trailing)

            RoundedRectangle(cornerRadius: WhatXMetrics.barRadius, style: .continuous)
                .fill(barFill)
                .frame(height: 22 * fontScale)
                .overlay {
                    HStack(spacing: 4) {
                        if isRestricted {
                            Image(systemName: "lock.fill")
                                .scaledFont(size: 10, weight: .medium)
                                .foregroundStyle(barTextColor)
                        }
                        Text(barLabel)
                            .whatXFont(.detail, weight: .medium)
                            .foregroundStyle(barTextColor)
                        if let lt = liveTransport, lt.tunneled {
                            Text("Tunnel")
                                .whatXFont(.detail, weight: .medium)
                                .foregroundStyle(barTextColor.opacity(0.5))
                        }
                    }
                }
                .help(isRestricted
                    ? "Data blocked by macOS. Approve the device in System Settings > Privacy & Security > Allow accessories to connect."
                    : "")
        }
    }

    private var powerIndicatorColor: Color {
        guard state.transport != .idle else { return .clear }
        return isLanePowered ? WhatXColor.green : WhatXColor.fill
    }

    // Muted tinted fill instead of solid color
    private var barFill: Color {
        // A blocked USB lane is a warning state -- amber fill, not healthy green.
        // A sleeping lane keeps its hue at half strength.
        let strength = isLanePowered ? 1.0 : 0.5
        if isRestricted { return WhatXColor.orangeTint.opacity(strength) }
        switch state.transport {
        case .thunderbolt: return WhatXColor.blueTint.opacity(strength)
        case .displayPort: return WhatXColor.purpleTint.opacity(strength)
        case .usb: return WhatXColor.blueTint.opacity(strength)
        case .idle: return WhatXColor.fill
        }
    }

    // Colored text on muted background instead of white on solid
    private var barTextColor: Color {
        // A blocked lane is a warning state -- amber text matches the amber fill.
        if isRestricted { return WhatXColor.orange }
        switch state.transport {
        case .thunderbolt: return WhatXColor.blue
        case .displayPort: return WhatXColor.purple
        case .usb: return WhatXColor.blue
        case .idle: return .clear
        }
    }

    private var barLabel: String {
        switch state.transport {
        case .thunderbolt:
            // Prefer live CIO transport data, fall back to TB link info
            if let lt = liveTransport, !lt.dataRate.isEmpty {
                return "CIO \u{00B7} \(lt.dataRate)"
            }
            if let tb = tbLink {
                return "CIO \u{00B7} \(tb.perLaneGbps) Gbps"
            }
            return "CIO"
        case .displayPort:
            // Prefer live DP transport data, fall back to PHY link rate
            if let lt = liveTransport, !lt.dataRate.isEmpty {
                return "DP \u{00B7} \(lt.dataRate)"
            }
            let rate = Self.formatDPLinkRate(dpLinkRate)
            if !rate.isEmpty {
                return "DP \u{00B7} \(rate)"
            }
            return "DisplayPort"
        case .usb:
            // A restricted link has no active data flow; IOKit reports "None"
            // as the data rate. Skip the rate entirely -- just label it blocked.
            if isRestricted {
                return "USB3 \u{00B7} Blocked"
            }
            // Prefer live USB3 transport data, fall back to device speed
            if let lt = liveTransport, !lt.dataRate.isEmpty {
                if !lt.generation.isEmpty {
                    return "USB3 \u{00B7} \(lt.dataRate) \u{00B7} \(lt.generation)"
                }
                return "USB3 \u{00B7} \(lt.dataRate)"
            }
            return "USB3"
        case .idle:
            return ""
        }
    }

    // Parse PHY "5.40Gbps/lane (HBR2)" into "5.4 Gbps" (fallback only)
    static func formatDPLinkRate(_ raw: String) -> String {
        guard !raw.isEmpty else { return "" }
        guard let slashIdx = raw.firstIndex(of: "/") else { return raw }
        let prefix = String(raw[raw.startIndex..<slashIdx])
            .replacingOccurrences(of: "Gbps", with: "")
        if let value = Double(prefix) {
            if value == value.rounded() {
                return "\(Int(value)) Gbps"
            }
            return String(format: "%.1f Gbps", locale: .current, value)
        }
        return raw
    }
}

struct USB2Bar: View {
    @Environment(\.fontScale) private var fontScale
    let active: Bool

    var body: some View {
        HStack(spacing: 6) {
            Color.clear.frame(width: 6, height: 6)
            Text("USB2")
                .whatXFont(.detail, design: .monospaced)
                .foregroundStyle(WhatXColor.text2)
                .frame(width: 54 * fontScale, alignment: .trailing)

            RoundedRectangle(cornerRadius: WhatXMetrics.barRadius, style: .continuous)
                .fill(active ? WhatXColor.blueTint : WhatXColor.fill)
                .frame(height: 22 * fontScale)
                .overlay {
                    if active {
                        Text("480 Mbps")
                            .whatXFont(.detail, weight: .medium)
                            .foregroundStyle(WhatXColor.blue)
                    }
                }
        }
    }
}

// MARK: - Helpers
