import SwiftUI
import WhatPortAppKit

struct SettingsView: View {
    // Launch-at-Login is a keep-alive LaunchAgent (see LaunchAtLogin): it starts
    // WhatPort at login and relaunches it if macOS stops it to free memory, while
    // still honouring a clean Quit.
    @State private var launchAtLogin = LaunchAtLogin.isEnabled

    // Window mode runs WhatPort as a regular Dock app with a standard window,
    // instead of menu-bar-only. AppDelegate observes this setting and switches
    // live when it changes.
    @ObservedObject private var settings = AppSettings.shared

    // Font-size multiplier for every panel. The slider below writes here and the
    // panels read it through the fontScale environment, so text resizes live.
    @ObservedObject private var fontScale = FontScaleStore.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Settings
            VStack(alignment: .leading, spacing: 12) {
                Text("Settings")
                    .whatXFont(.title)
                    .padding(.horizontal, 4)

                WhatXGroup {
                    WhatXGroupRow(isFirst: true) {
                        switchRow(
                            "Launch at Login",
                            caption: "Keeps recording running, and restarts WhatPort if it's stopped unexpectedly (for example, when macOS quits it to free memory). A normal Quit still quits. Turn this off to stop it relaunching.",
                            isOn: $launchAtLogin
                        )
                        .onChange(of: launchAtLogin) { _, newValue in
                            setLaunchAtLogin(newValue)
                        }
                    }

                    WhatXGroupRow {
                        switchRow(
                            "Show in Dock",
                            caption: "Runs WhatPort as a normal app with a Dock icon and a window, instead of living in the menu bar. Closing the window quits the app.",
                            isOn: $settings.windowMode
                        )
                    }

                    WhatXGroupRow {
                        // Disabled in window mode: there is no menu bar item to badge.
                        switchRow(
                            "Show Port Count in Menu Bar",
                            caption: "Shows the active/total port count next to the menu bar icon. Turn it off for an icon only.",
                            isOn: $settings.showPortCount,
                            disabled: settings.windowMode
                        )
                        // On the row, not the Toggle: a disabled control is a shaky place
                        // to hang a tooltip, and the row is what the user hovers.
                        .help(settings.windowMode ? "Only applies in menu bar mode." : "")
                    }

                    WhatXGroupRow {
                        fontSizeRow
                    }
                }
            }
            .padding(.horizontal, WhatXMetrics.panelPadding)
            .padding(.top, 14)
            .padding(.bottom, 12)

            Spacer()

            // Plugin settings sections (license status, Flight Recorder data, etc.)
            ForEach(
                Array(PluginRegistry.shared.settingsSections.enumerated()),
                id: \.offset
            ) { _, builder in
                builder()
            }

            // About
            WhatXSeparator()

            VStack(alignment: .leading, spacing: 4) {
                Text("WhatPort")
                    .whatXFont(.body, weight: .medium)
                Text("Version \(appVersion)")
                    .whatXFont(.detail)
                    .foregroundStyle(WhatXColor.text2)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
    }

    // Label and caption on the left, switch on the right: the WhatX settings
    // row. labelsHidden keeps the title as the switch's accessibility label.
    // The label dims by hand when disabled, since it is no longer the
    // control's own (macOS only dims a control's built-in label).
    private func switchRow(_ title: String, caption: String, isOn: Binding<Bool>, disabled: Bool = false) -> some View {
        WhatXSwitchRow(title, caption: caption, isOn: isOn, disabled: disabled)
    }

    private var fontSizeRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Font Size")
                    .whatXFont(.body)
                Spacer()
                Text(verbatim: "\(Int((fontScale.fontSize * 100).rounded()))%")
                    .whatXFont(.body)
                    .monospacedDigit()
                    .foregroundStyle(WhatXColor.text2)
            }
            HStack(spacing: 8) {
                Image(systemName: "textformat.size.smaller")
                    .whatXFont(.body)
                    .foregroundStyle(WhatXColor.text2)
                Slider(value: $fontScale.fontSize, in: FontScaleStore.range, step: 0.1)
                Image(systemName: "textformat.size.larger")
                    .whatXFont(.body)
                    .foregroundStyle(WhatXColor.text2)
            }

            Text("Resizes text across every panel. Useful on high-resolution displays where the default text feels small.")
                .whatXFont(.small)
                .foregroundStyle(WhatXColor.text2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        // Resync the toggle to the real state if register/unregister failed, so it
        // never shows a value that didn't take.
        if !LaunchAtLogin.setEnabled(enabled) {
            launchAtLogin = LaunchAtLogin.isEnabled
        }
    }
}
