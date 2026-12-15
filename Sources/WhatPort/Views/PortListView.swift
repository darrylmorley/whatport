import SwiftUI
import WhatPortCore
import WhatPortAppKit

struct PortListView: View {
    // Compact base width for the one-port-per-row list. Widens with
    // the font scale (only grows, never shrinks below 360) so larger text gets
    // room to breathe instead of truncating sooner. The popover takes its
    // size from this view's preferred content size.
    static let baseWidth: CGFloat = 360
    static func width(forScale scale: Double) -> CGFloat {
        baseWidth * max(1, scale)
    }

    var portManager: PortManager
    var footerContext: FooterContext
    @State private var selectedPortID: Int?
    // Measured heights that size the list view to its content.
    @State private var topChromeHeight: CGFloat = 0
    @State private var listHeight: CGFloat = 0
    @State private var footerHeight: CGFloat = 0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // Observed here so changing the slider re-renders this root and pushes the
    // new multiplier down through the whole popover/window tree via .environment.
    @ObservedObject private var fontScale = FontScaleStore.shared

    // Drives the "update available" banner at the top of the list.
    @ObservedObject private var updates = UpdateChecker.shared

    // The popover and window hosts get different surfaces (see body).
    @ObservedObject private var settings = AppSettings.shared

    var body: some View {
        VStack(spacing: 0) {
            if let panelIndex = footerContext.showingPanelIndex {
                pluginPanel(index: panelIndex)
                    .transition(pushTransition(edge: .trailing))
            } else if footerContext.showingSettings {
                settingsPanel
                    .transition(pushTransition(edge: .trailing))
            } else if let selectedID = selectedPortID,
               let port = portManager.ports.first(where: { $0.id == selectedID }) {
                detailView(port: port)
                    .transition(pushTransition(edge: .trailing))
            } else {
                listView
                    .transition(pushTransition(edge: .leading))
            }
        }
        .clipped()
        #if DEBUG
        .onAppear {
            // Once per launch: a reopened popover keeps the user's own choice.
            guard !DebugCapture.didShowPort,
                  let id = DebugCapture.argument(after: "--show-port").flatMap(Int.init) else { return }
            DebugCapture.didShowPort = true
            selectedPortID = id
        }
        #endif
        .frame(width: Self.width(forScale: fontScale.fontSize))
        // Glass on macOS 26+, kept readable over a dark desktop (issue #1)
        // by a material layer; see whatXPopoverSurface. Window mode keeps
        // the square thick material.
        .whatXPopoverSurface(inWindow: settings.windowMode)
        // Full-contrast primary text: `.primary` below resolves to this
        // explicit colour rather than the system label colour.
        .foregroundStyle(WhatXColor.text)
        // Every number in the popover lines up: monospaced digits throughout.
        .monospacedDigit()
        .environment(\.fontScale, fontScale.fontSize)
    }

    // Push-style navigation: panels slide in from an edge with a fade, like a
    // NavigationStack push. Falls back to a plain fade when Reduce Motion is on.
    private func pushTransition(edge: Edge) -> AnyTransition {
        guard !reduceMotion else { return .opacity }
        return .asymmetric(
            insertion: .move(edge: edge).combined(with: .opacity),
            removal: .move(edge: edge).combined(with: .opacity)
        )
    }

    // MARK: - Plugin panel (e.g. Pro upsell)

    @ViewBuilder
    private func pluginPanel(index: Int) -> some View {
        let panels = PluginRegistry.shared.panelBuilders
        if index < panels.count {
            panels[index]({
                withAnimation(.easeInOut(duration: 0.2)) {
                    self.footerContext.dismissPanel()
                }
            })
            .frame(height: 420)
        }
    }

    // MARK: - List View

    // Tallest the list view grows before its content scrolls, at 1x text.
    // Measured 792.5 pt with the update banner, the tiles, the power card
    // and a Ports card of one connected and three idle ports; 820 leaves
    // room for a device name that wraps to two lines. The detail view
    // takes the list's height (detailHeight).
    static let maxListHeight: CGFloat = 820

    // Room left on a screen for the popover's arrow and outer inset.
    static let screenMargin: CGFloat = 60

    // The list cap scaled by the text size, but never taller than the
    // shortest screen's usable height (less the margin), since the popover
    // can open on any of them. Size only: where it opens is unchanged.
    static func listHeightCap(fontScale: CGFloat, screenHeights: [CGFloat]) -> CGFloat {
        let scaled = maxListHeight * max(1, fontScale)
        guard let shortest = screenHeights.min() else { return scaled }
        return min(scaled, shortest - screenMargin)
    }

    // The detail view's old fixed height, kept as its floor: a short list
    // (one or two ports) would leave the detail cards too little room.
    nonisolated static let minimumDetailHeight: CGFloat = 560

    // The detail view takes the list view's last height, so opening a port
    // does not change the popover's size, but no less than its old 560 pt;
    // the cap wins over that floor on a short screen. Before the list has been measured (a launch
    // straight into a port) it uses the cap. Size only.
    nonisolated static func detailHeight(listHeight: CGFloat, cap: CGFloat) -> CGFloat {
        guard listHeight > 0 else { return cap }
        return min(cap, max(listHeight, minimumDetailHeight))
    }

    // The list view's whole height (header and banners, list, footer), or 0
    // until all three have been measured. The heights keep their last
    // values while the detail view is showing.
    nonisolated static func listViewHeight(topChrome: CGFloat, viewport: CGFloat, footer: CGFloat) -> CGFloat {
        guard topChrome > 0, viewport > 0, footer > 0 else { return 0 }
        return topChrome + viewport + footer
    }

    private var measuredListViewHeight: CGFloat {
        Self.listViewHeight(topChrome: topChromeHeight, viewport: listViewportHeight, footer: footerHeight)
    }

    private var detailViewHeight: CGFloat {
        let screenHeights = NSScreen.screens.map(\.visibleFrame.height)
        let cap = Self.listHeightCap(fontScale: fontScale.fontSize, screenHeights: screenHeights)
        return Self.detailHeight(listHeight: measuredListViewHeight, cap: cap)
    }

    private var listView: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                header

                if portManager.confirmedPortDataTier == .thunderboltOnly {
                    reducedDetailBanner
                    WhatXSeparator()
                }

                if let update = updates.available {
                    UpdateBanner(update: update)
                }
            }
            .background(heightReader(TopChromeHeightKey.self))

            if portManager.ports.isEmpty {
                emptyState
                Spacer()
            } else {
                ScrollView {
                    portList
                        .background(heightReader(ListHeightKey.self))
                }
                .frame(height: listViewportHeight)
            }
            footer
                .background(heightReader(FooterHeightKey.self))
        }
        // Empty/scanning state keeps the old fixed height; with ports the
        // view fits its content up to maxListHeight.
        .frame(height: portManager.ports.isEmpty ? 420 : nil)
        .onPreferenceChange(TopChromeHeightKey.self) { topChromeHeight = $0 }
        .onPreferenceChange(ListHeightKey.self) { listHeight = $0 }
        .onPreferenceChange(FooterHeightKey.self) { footerHeight = $0 }
    }

    // The whole list when it fits under the cap, else whatever room the cap
    // leaves after the header, banners and footer (the list then scrolls).
    private var listViewportHeight: CGFloat {
        let screenHeights = NSScreen.screens.map(\.visibleFrame.height)
        let cap = Self.listHeightCap(fontScale: fontScale.fontSize, screenHeights: screenHeights) - topChromeHeight - footerHeight
        return max(0, min(listHeight, cap))
    }

    private func heightReader<Key: PreferenceKey>(_ key: Key.Type) -> some View where Key.Value == CGFloat {
        GeometryReader { proxy in
            Color.clear.preference(key: key, value: proxy.size.height)
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 11) {
            WhatXAppIconTile(glyph: appGlyph)
            VStack(alignment: .leading, spacing: 1) {
                Text("WhatPort")
                    .whatXFont(.title)
                    .foregroundStyle(.primary)
                if !headerStatusLine.isEmpty {
                    Text(headerStatusLine)
                        .whatXFont(.detail)
                        .monospacedDigit()
                        .foregroundStyle(WhatXColor.text2)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 8)
            headerButtons
        }
        .padding(.horizontal, 14)
        .padding(.top, 14)
        .padding(.bottom, 12)
    }

    // The menu bar glyph, reused inside the header's icon tile.
    private var appGlyph: Image {
        if let image = Bundle.whatPortResources.image(forResource: "MenuBarIcon") {
            return Image(nsImage: image)
        }
        return Image(systemName: "cable.connector")
    }

    // The Mac's charge state; see PopoverHeaderStatus.
    private var headerStatusLine: String {
        PopoverHeaderStatus.line(
            chargingStatus: portManager.chargingStatus,
            wallWatts: portManager.systemWallPowerWatts,
            noBattery: portManager.noBatteryInstalled,
            activePorts: portManager.activePortCount,
            portCount: portManager.portCount
        )
    }

    // Plugin buttons (Flight Recorder, etc.) then Settings, on one capsule.
    private var headerButtons: some View {
        HStack(spacing: 2) {
            ForEach(
                Array(PluginRegistry.shared.footerButtonBuilders.enumerated()),
                id: \.offset
            ) { _, builder in
                builder(footerContext)
            }

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    footerContext.showingSettings = true
                }
            } label: {
                Image(systemName: "gearshape")
                    .whatXFont(.body)
            }
            .buttonStyle(WhatXIconButtonStyle())
            .help("Settings")
        }
        .whatXTray()
    }

    // On an unplugged laptop the SMC DC-in rail (VD0R/ID0R/PDTR) does not
    // read exactly zero, it reads a few milliwatts. Desktop Macs idle far
    // above that, so a 1 W floor filters the ghost reading; the header uses
    // it to tell a desktop from a laptop on battery.
    nonisolated static let minimumWallPowerWatts = 1.0

    // Reduced-detail note: this Mac's port controller doesn't publish the
    // HPM roster (Intel, or an Apple Silicon Mac without one), so the app is
    // running on the Thunderbolt socket roster alone. Kept quiet (footnote,
    // secondary) rather than a full banner: it's informational, not a warning.
    private var reducedDetailBanner: some View {
        Text("Reduced detail: this Mac doesn't report USB-C port-controller data.")
            .whatXFont(.small)
            .foregroundStyle(WhatXColor.text2)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
    }

    @ViewBuilder
    private var emptyState: some View {
        if portManager.confirmedPortDataTier == .none {
            VStack(spacing: 8) {
                Image(systemName: "bolt.horizontal")
                    .whatXFont(.largeTitle, weight: .regular)
                    .foregroundStyle(WhatXColor.text2)
                Text(portManager.thunderboltControllerPresentButSilent
                     ? "No ports reported"
                     : "No ports found on this Mac")
                    .whatXFont(.heading)
                    .foregroundStyle(.secondary)
                Text(portManager.thunderboltControllerPresentButSilent
                     ? "This Mac has a Thunderbolt controller, but it isn't publishing any ports right now."
                     : "WhatPort couldn't find any Thunderbolt or USB-C ports to monitor.")
                    .whatXFont(.body)
                    .foregroundStyle(WhatXColor.text2)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 28)
        } else {
            VStack(spacing: 8) {
                Image(systemName: "bolt.horizontal")
                    .whatXFont(.largeTitle, weight: .regular)
                    .foregroundStyle(WhatXColor.text2)
                Text("Scanning ports\u{2026}")
                    .whatXFont(.body)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 28)
        }
    }

    // One port per row: connected ports as full cards, then idle ports as
    // single lines grouped in one card. Each group keeps port order.
    private var portList: some View {
        let groups = PortListGroups(ports: portManager.ports, lifecyclePhases: portManager.lifecyclePhases)
        let summary = PopoverSummary(ports: portManager.ports, incomingPowerHistory: portManager.incomingPowerHistory)
        return VStack(spacing: WhatXMetrics.cardSpacing) {
            tileGrid(summary)
            #if DEBUG
                .debugLayoutLog("tiles")
            #endif
            powerGraphCard(summary)
            #if DEBUG
                .debugLayoutLog("graph")
            #endif
            portsCard(groups)
            #if DEBUG
                .debugLayoutLog("ports")
            #endif
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 8)
    }

    // The family's 2 x 2 grid of at-a-glance figures, above the ports.
    private func tileGrid(_ summary: PopoverSummary) -> some View {
        let ports = portManager.ports
        let powerIn = PopoverTiles.powerIn(summary, chargingStatus: portManager.chargingStatus, wallWatts: portManager.systemWallPowerWatts, noBattery: portManager.noBatteryInstalled)
        let powerOut = PopoverTiles.powerOut(summary)
        let active = PopoverTiles.activePorts(summary, ports: ports)
        let link = PopoverTiles.fastestLink(summary, ports: ports)
        let spacing = WhatXMetrics.tileGridSpacing
        return LazyVGrid(columns: [GridItem(.flexible(), spacing: spacing), GridItem(.flexible(), spacing: spacing)], spacing: spacing) {
            WhatXMetricTile(symbol: "bolt.fill", color: WhatXColor.green, title: "Power In",
                            value: powerIn.value, detail: powerIn.detail, empty: powerIn.empty)
            WhatXMetricTile(symbol: "powerplug.fill", color: WhatXColor.blue, title: "Power Out",
                            value: powerOut.value, detail: powerOut.detail, empty: powerOut.empty)
            WhatXMetricTile(symbol: "cable.connector", color: WhatXColor.purple, title: "Active Ports",
                            value: active.value, detail: active.detail, empty: active.empty)
            WhatXMetricTile(symbol: "arrow.left.arrow.right", color: WhatXColor.orange, title: "Fastest Link",
                            value: link.value, detail: link.detail, empty: link.empty)
        }
    }

    // The last minute of power in, as WhatGPU's power card: heading with the
    // average, a sparkline, then Low / Peak / Out. Only shown
    // once there are two samples and power came in during the window.
    @ViewBuilder
    private func powerGraphCard(_ summary: PopoverSummary) -> some View {
        if PopoverPowerGraph.isShown(summary) {
            let graph = PopoverPowerGraph(summary)
            WhatXSparklineCard(
                title: "Power In \u{00B7} Last Minute",
                average: graph.average,
                values: summary.incomingPowerSeries,
                floor: 2,
                line: WhatXColor.green,
                area: WhatXColor.greenTint,
                columns: graph.columns,
                accessibilityLabel: graph.accessibilityLabel
            )
        }
    }

    // Every port in one headed card: connected ports first as two-line rows,
    // then idle ports as single lines. A row opens the port's detail view.
    private func portsCard(_ groups: PortListGroups) -> some View {
        let shape = RoundedRectangle(cornerRadius: WhatXMetrics.rowCardRadius, style: .continuous)
        return VStack(spacing: 0) {
            WhatXCardHeading("Ports")
            ForEach(groups.active) { port in
                PortCardView(
                    port: port,
                    isCharging: portManager.isCharging,
                    fullyCharged: portManager.fullyCharged,
                    lifecyclePhase: portManager.lifecyclePhases[port.id],
                    footerContext: footerContext
                ) {
                    select(port)
                }
            }
            ForEach(groups.idle) { port in
                Button {
                    select(port)
                } label: {
                    IdlePortLine(port: port)
                }
                .buttonStyle(WhatXCompactRowButtonStyle(isFirst: false))
            }
        }
        .clipShape(shape)
        .whatXPopoverCard()
    }

    private func select(_ port: PortState) {
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedPortID = port.id
        }
    }

    private var footer: some View {
        VStack(spacing: 0) {
            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                HStack(spacing: 10) {
                    WhatXMenuRowIcon(systemImage: "power")
                    Text("Quit WhatPort")
                        .whatXFont(.body)
                        .foregroundStyle(.primary)
                    Spacer(minLength: 8)
                    Text("v\(appVersion)")
                        .whatXFont(.detail)
                        .monospacedDigit()
                        .foregroundStyle(WhatXColor.text2)
                }
            }
            .buttonStyle(WhatXMenuRowButtonStyle())
        }
        .whatXRowGroupCard()
        .padding(.horizontal, 14)
        .padding(.bottom, 14)
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }

    // MARK: - Detail View

    private func detailView(port: PortState) -> some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedPortID = nil
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                }
                .buttonStyle(WhatXCapsuleButtonStyle(quiet: true))
                Spacer()
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 9)

            WhatXSeparator()

            PortDetailView(
                port: port,
                powerHistory: portManager.powerHistory[port.id] ?? [],
                powerMeteringAvailable: portManager.powerMeteringAvailable,
                isCharging: portManager.isCharging,
                fullyCharged: portManager.fullyCharged,
                chargingStatus: portManager.chargingStatus,
                acknowledged: portManager.recorder?.acknowledgedCounters(forPort: port.id),
                // Live tier, not the confirmed one: this hides the lane card,
                // and hiding it a snapshot early is harmless where showing a
                // lane state the snapshot has no PHY for would be a false
                // claim. The banner and empty state use the confirmed tier,
                // because those are wording rather than data.
                reducedDetail: portManager.portDataTier == .thunderboltOnly,
                lifecyclePhase: portManager.lifecyclePhases[port.id]
            )
        }
        .frame(height: detailViewHeight)
    }
    // MARK: - Settings Panel

    private var settingsPanel: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        footerContext.showingSettings = false
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                }
                .buttonStyle(WhatXCapsuleButtonStyle(quiet: true))
                Spacer()
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 9)

            WhatXSeparator()

            // Scroll the settings body so the pinned Back header above stays
            // tappable. Without this, a tall body - e.g. when the Pro Flight
            // Recorder plugin injects its licence / history / health-counter
            // sections - overflows the fixed 420pt panel, gets cut off by the
            // outer .clipped(), and pushes Back above the visible area with no
            // way to reach it.
            //
            // minHeight = the viewport height keeps SettingsView filling the
            // panel when its content is short (base build), so its trailing
            // Spacer still pins the About block to the bottom instead of
            // bunching it under the toggles. When the body is taller than the
            // viewport (Pro sections present), it simply scrolls.
            GeometryReader { proxy in
                ScrollView {
                    SettingsView()
                        .frame(minHeight: proxy.size.height)
                }
            }
        }
        .frame(height: 420)
    }
}

// MARK: - Port rows

extension PortState {
    // "Port N", or "MagSafe" for the MagSafe port.
    var listLabel: String {
        switch portType {
        case .magSafe: return "MagSafe"
        case .usbC: return "Port \(id)"
        }
    }
}

// An idle port as a muted copy of the connected row: grey tile with the
// port's glyph, the port name, a grey "Idle" pill and the chevron, one line.
private struct IdlePortLine: View {
    let port: PortState

    var body: some View {
        HStack(spacing: 12) {
            WhatXIconTile.muted(systemImage: port.portType.idleSymbolName, size: WhatXMetrics.portIconTile)
            Text(port.listLabel)
                .whatXFont(.body)
                .foregroundStyle(.primary)
                .monospacedDigit()
                .lineLimit(1)
            Spacer(minLength: 4)
            WhatXPill.muted("Idle")
                .fixedSize()
            Image(systemName: "chevron.right")
                .scaledFont(size: 12, weight: .semibold)
                .foregroundStyle(WhatXColor.text2)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

// A connected port as a row of the Ports card: icon, device name (or the
// summary when no device is named) over the port and summary, live watts.
struct PortCardView: View {
    let port: PortState
    var isCharging: Bool = false
    var fullyCharged: Bool = false
    var lifecyclePhase: PortLifecyclePhase? = nil
    // For plugin row hooks (context menu, accessory). Nil in previews/tests.
    var footerContext: FooterContext? = nil
    let onSelect: () -> Void
    // Drives the icon's breathing opacity while a lifecycle phase is active.
    // Toggled once per phase start inside a repeatForever animation (see
    // protocolIndicator), not polled.
    @State private var isPulsing = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.fontScale) private var fontScale

    var body: some View {
        Button(action: onSelect) {
            cardContent
                .padding(.vertical, 8)
        }
        .buttonStyle(WhatXCompactRowButtonStyle(isFirst: false))
        .modifier(PluginRowMenu(items: menuItems))
        // Cross-fades the text and icon when a lifecycle phase starts,
        // changes, or hands off to the normal connected rendering.
        .animation(.easeInOut(duration: 0.2), value: lifecyclePhase)
        .onAppear { updatePulse(for: lifecyclePhase) }
        .onChange(of: lifecyclePhase) { _, newPhase in
            updatePulse(for: newPhase)
        }
        // Reduce Motion can be toggled mid-phase (System Settings, or the
        // accessibility shortcut), so the pulse has to react to it directly,
        // not just at phase start.
        .onChange(of: reduceMotion) { _, _ in
            updatePulse(for: lifecyclePhase)
        }
    }

    private var cardContent: some View {
        HStack(spacing: 12) {
            protocolIndicator
            VStack(alignment: .leading, spacing: 1) {
                Text(rowText.title)
                    .whatXFont(.body, weight: .medium)
                    .monospacedDigit()
                    .foregroundStyle(.primary)
                    // A long device name wraps to a second line rather than
                    // shrinking or cutting off; it truncates only after that.
                    .lineLimit(2)
                    .truncationMode(.tail)
                    .fixedSize(horizontal: false, vertical: true)
                    // A plain String swap on Text is not animatable on its
                    // own; this is what makes .animation(value: lifecyclePhase)
                    // cross-fade Detecting/Negotiating/the real summary.
                    .contentTransition(.opacity)
                Text(rowText.subtitle)
                    .whatXFont(.detail)
                    .foregroundStyle(WhatXColor.text2)
                    .monospacedDigit()
                    .lineLimit(1)
                    .contentTransition(.opacity)
            }
            // The text takes every point the pill and chevron don't need.
            .layoutPriority(1)
            Spacer(minLength: 4)
            ForEach(Array(accessories.enumerated()), id: \.offset) { _, accessory in
                accessory
            }
            if let power = port.power {
                // Fixed width for values under 100 W, so the name beside it
                // doesn't re-wrap (and resize the card) as the watts change.
                WhatXPill(WattsFormat.string(power.watts), foreground: WhatXColor.green, tint: WhatXColor.greenTint, widthTemplate: "88.8 W")
                    .fixedSize()
            }
            Image(systemName: "chevron.right")
                .scaledFont(size: 12, weight: .semibold)
                .foregroundStyle(WhatXColor.text2)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var menuItems: [AnyView] {
        guard let footerContext else { return [] }
        return PluginRegistry.shared.portRowMenuBuilders.compactMap { $0(port, footerContext) }
    }

    private var accessories: [AnyView] {
        PluginRegistry.shared.portRowAccessoryBuilders.compactMap { $0(port) }
    }

    private var rowText: PortRowText {
        PortRowText(deviceName: port.deviceName, isActive: port.isActive, isConnecting: lifecyclePhase != nil, portLabel: port.listLabel, speed: port.linkSpeed?.label, summary: summaryText)
    }

    // Starts (or stops) the icon's breathing opacity for the duration of a
    // lifecycle phase. detecting -> negotiating leaves an already-running
    // pulse alone (no restart, no stacked animations); only a genuine start
    // or stop touches isPulsing.
    private func updatePulse(for phase: PortLifecyclePhase?) {
        guard phase != nil, !reduceMotion else {
            // repeatForever's stop/restart idiom is known-unreliable on some
            // SwiftUI versions when the property is just assigned outside an
            // animation block. A zero-duration animation deterministically
            // replaces the repeating animation on this property instead of
            // relying on transaction coalescing.
            withAnimation(.linear(duration: 0)) {
                isPulsing = false
            }
            return
        }
        guard !isPulsing else { return }
        withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
            isPulsing = true
        }
    }

    private var protocolIndicator: some View {
        WhatXIconTile(
            systemImage: lifecyclePhase != nil ? "ellipsis" : port.primaryProtocol.symbolName,
            foreground: WhatXColor.onFill,
            tint: iconFill,
            size: WhatXMetrics.portIconTile
        )
        // Gated on !reduceMotion too so the icon snaps to fully opaque the
        // instant Reduce Motion is enabled, rather than waiting on
        // isPulsing's last animated value to settle.
        .opacity(lifecyclePhase != nil && !reduceMotion && isPulsing ? 0.4 : 1.0)
    }

    // A phase in progress overrides the committed protocol colour with a
    // neutral "working" colour, distinct from every committed state.
    private var iconFill: Color {
        if lifecyclePhase != nil { return WhatXColor.cyan }
        if port.isActive { return port.primaryProtocol.accentColor }
        return WhatXColor.fill
    }

    private var summaryText: String {
        PortSummaryText.text(for: port, lifecyclePhase: lifecyclePhase, isCharging: isCharging, fullyCharged: fullyCharged)
    }

}

// MARK: - Height measuring

// Adds a context menu only when plugins contributed items, so a free build
// never shows an empty menu.
private struct PluginRowMenu: ViewModifier {
    let items: [AnyView]

    func body(content: Content) -> some View {
        if items.isEmpty {
            content
        } else {
            content.contextMenu {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    item
                }
            }
        }
    }
}

private struct TopChromeHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

private struct ListHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

private struct FooterHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
