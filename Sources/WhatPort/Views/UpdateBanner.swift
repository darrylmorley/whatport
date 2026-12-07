import SwiftUI
import WhatPortAppKit

// Shown at the top of the port list when a newer release is available. Drives
// the self-update flow (download, verify, swap) via Installer, falling back to
// the GitHub release page when the in-place update can't run here.
struct UpdateBanner: View {
    let update: AvailableUpdate
    @ObservedObject private var installer = Installer.shared

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Image(systemName: "arrow.down.circle")
                .scaledFont(size: 16)
                .foregroundStyle(WhatXColor.blue)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text("WhatPort \(update.version) Available")
                    .whatXFont(.heading)
                    .monospacedDigit()
                    .lineLimit(1)
                content
            }
            Spacer(minLength: 4)
            trailingAction
        }
        .padding(rowPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Tint only, no edge, as in the design.
        .background(
            WhatXColor.blueTint,
            in: RoundedRectangle(cornerRadius: WhatXMetrics.rowCardRadius, style: .continuous)
        )
        .padding(.horizontal, 14)
        .padding(.bottom, 8)
    }

    // A slim row: 9 around, 12 on the leading side.
    private var rowPadding: EdgeInsets {
        EdgeInsets(top: 9, leading: 12, bottom: 9, trailing: 9)
    }

    // The line under the title: "Release notes" as a text link, the progress
    // label while installing, or the failure / blocked message.
    @ViewBuilder
    private var content: some View {
        switch installer.state {
        case .idle:
            releaseNotesLink
        case .downloading:
            progressLabel("Downloading\u{2026}")
        case .verifying:
            progressLabel("Verifying\u{2026}")
        case .installing:
            progressLabel("Installing\u{2026}")
        case .failed(let message):
            VStack(alignment: .leading, spacing: 1) {
                Text("Update Failed: \(message)")
                    .whatXFont(.detail)
                    .foregroundStyle(WhatXColor.text2)
                    .fixedSize(horizontal: false, vertical: true)
                releaseNotesLink
            }
        case .blocked(let message):
            VStack(alignment: .leading, spacing: 1) {
                Text(message)
                    .whatXFont(.detail)
                    .foregroundStyle(WhatXColor.text2)
                    .fixedSize(horizontal: false, vertical: true)
                releaseNotesLink
            }
        }
    }

    // The capsule on the right: Update when idle, Retry after a failure,
    // a spinner while installing. Update/Retry only when the in-place
    // install can run (downloadURL present), as before.
    @ViewBuilder
    private var trailingAction: some View {
        switch installer.state {
        case .idle:
            if update.downloadURL != nil {
                Button("Update") { installer.install(update) }
                    .buttonStyle(WhatXProminentButtonStyle())
            }
        case .downloading, .verifying, .installing:
            ProgressView().controlSize(.small)
        case .failed:
            if update.downloadURL != nil {
                Button("Retry") { installer.install(update) }
                    .buttonStyle(WhatXProminentButtonStyle())
            }
        case .blocked:
            EmptyView()
        }
    }

    private var releaseNotesLink: some View {
        Button("Release Notes") { NSWorkspace.shared.open(update.url) }
            .buttonStyle(.plain)
            .whatXFont(.detail)
            .foregroundStyle(WhatXColor.text2)
    }

    private func progressLabel(_ label: String) -> some View {
        Text(label)
            .whatXFont(.detail)
            .foregroundStyle(WhatXColor.text2)
    }
}
