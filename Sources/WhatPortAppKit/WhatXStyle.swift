import SwiftUI
import AppKit

// Shared visual style for the WhatX apps (WhatPort, WhatCable, ...): colours,
// radii and the handful of reusable pieces (cards, pills, icon tiles, buttons)
// from the WhatX design reference. Lives in WhatPortAppKit so the OSS views and
// the Pro plugin views draw from one source. Styling only: nothing here reads
// or changes app state.

// MARK: - Colours

public enum WhatXColor {
    // Primary text: full contrast. Set as the popover's foreground style so
    // `.primary` resolves to it instead of the system label colour.
    public static let text = dynamic(light: rgb(0x1d, 0x1d, 0x1f), dark: rgb(0xf5, 0xf5, 0xf7))

    // The popover surface tint laid over the glass. Both are more opaque than
    // the design's tokens. Light (design .74): built against SDK 26+, the
    // popover's real glass lets a dark wallpaper through (measured #e1e1e3 at
    // .74); .93 lands on ~#f0f1f3. Dark (design rgba(36,36,40,.72)): the system
    // popover lifted dark content (#363639 from the design value); this value
    // lands near the design's ~#1d1f26.
    public static let surface = dynamic(light: rgba(246, 246, 249, 0.93), dark: rgba(25, 25, 28, 0.95))

    // Secondary text. Slightly warmer and stronger than .secondary so 11pt
    // labels keep 4.5:1 contrast on the card fill.
    public static let text2 = dynamic(light: rgb(0x5c, 0x5c, 0x63), dark: rgb(0xa8, 0xa8, 0xb0))

    // Card surface on top of the popover material.
    public static let card = dynamic(light: white(1, 0.72), dark: white(1, 0.06))

    // The selected segment of a segmented control, raised off the fill track.
    public static let segmentThumb = dynamic(light: white(1, 1), dark: white(1, 0.18))
    public static let cardEdge = dynamic(light: white(0, 0.05), dark: white(1, 0.06))

    // Neutral fill for chips, trays, hover states and empty bars.
    public static let fill = dynamic(light: rgba(120, 120, 128, 0.12), dark: rgba(118, 118, 128, 0.26))

    // Hairline between sections.
    public static let separator = dynamic(light: white(0, 0.08), dark: white(1, 0.10))

    // Glyph on a solid accent fill (e.g. a filled port icon circle).
    public static let onFill = dynamic(light: rgb(0xff, 0xff, 0xff), dark: rgb(0x1d, 0x1d, 0x1f))

    // Accent hues. Each has a readable foreground and a soft tint for fills.
    public static let green = dynamic(light: rgb(0x1c, 0x7d, 0x36), dark: rgb(0x3d, 0xdc, 0x63))
    public static let greenTint = dynamic(light: rgba(52, 199, 89, 0.16), dark: rgba(48, 209, 88, 0.18))

    public static let orange = dynamic(light: rgb(0xb5, 0x5a, 0x00), dark: rgb(0xff, 0xa5, 0x3a))
    public static let orangeTint = dynamic(light: rgba(255, 149, 0, 0.18), dark: rgba(255, 159, 10, 0.20))

    public static let blue = dynamic(light: rgb(0x0a, 0x63, 0xc9), dark: rgb(0x5a, 0xa9, 0xff))
    public static let blueTint = dynamic(light: rgba(0, 122, 255, 0.13), dark: rgba(10, 132, 255, 0.22))

    public static let purple = dynamic(light: rgb(0x7a, 0x3d, 0xb8), dark: rgb(0xcf, 0x86, 0xf5))
    public static let purpleTint = dynamic(light: rgba(175, 82, 222, 0.14), dark: rgba(191, 90, 242, 0.20))

    // Not in the reference palette; derived the same way (dark readable
    // foreground on light, bright foreground on dark) for the states WhatPort
    // already colours yellow, red and cyan.
    public static let yellow = dynamic(light: rgb(0x8a, 0x6a, 0x00), dark: rgb(0xff, 0xd6, 0x0a))
    public static let yellowTint = dynamic(light: rgba(255, 204, 0, 0.20), dark: rgba(255, 214, 10, 0.20))

    public static let red = dynamic(light: rgb(0xc4, 0x25, 0x1b), dark: rgb(0xff, 0x69, 0x61))
    public static let redTint = dynamic(light: rgba(255, 59, 48, 0.14), dark: rgba(255, 69, 58, 0.20))

    public static let cyan = dynamic(light: rgb(0x00, 0x7a, 0x99), dark: rgb(0x5a, 0xd8, 0xf5))
    public static let cyanTint = dynamic(light: rgba(50, 173, 230, 0.16), dark: rgba(100, 210, 255, 0.20))

    // MARK: Builders

    private static func dynamic(light: NSColor, dark: NSColor) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light
        })
    }

    private static func rgb(_ red: Int, _ green: Int, _ blue: Int) -> NSColor {
        rgba(red, green, blue, 1)
    }

    private static func rgba(_ red: Int, _ green: Int, _ blue: Int, _ alpha: Double) -> NSColor {
        NSColor(srgbRed: CGFloat(red) / 255, green: CGFloat(green) / 255, blue: CGFloat(blue) / 255, alpha: alpha)
    }

    private static func white(_ white: Double, _ alpha: Double) -> NSColor {
        NSColor(white: white, alpha: alpha)
    }
}

// MARK: - Metrics

public enum WhatXMetrics {
    public static let cardRadius: CGFloat = 16
    public static let groupRadius: CGFloat = 12
    public static let tileRadius: CGFloat = 10
    public static let barRadius: CGFloat = 8
    public static let cardPadding: CGFloat = 14
    public static let cardSpacing: CGFloat = 8
    public static let panelPadding: CGFloat = 12
    public static let popoverRadius: CGFloat = 24
    public static let rowCardRadius: CGFloat = 18
    public static let rowCardPadding: CGFloat = 12
    public static let portIconTile: CGFloat = 28
    public static let compactRowHeight: CGFloat = 34

    // Popover tiles, graph and card headings: values copied from WhatGPU
    // (Tile, Sparkline, CardHeading) so the family's popovers match.
    public static let tileIconDisc: CGFloat = 34
    public static let tileGlyph: CGFloat = 16
    public static let tilePadding: CGFloat = 12
    public static let tileMinContentHeight: CGFloat = 88
    public static let tileGridSpacing: CGFloat = 8
    public static let sparklineHeight: CGFloat = 40
    public static let sparklineLineWidth: CGFloat = 2
    public static let cardHeadingTop: CGFloat = 10
    public static let cardHeadingBottom: CGFloat = 6
    /// GroupedCard rows: vertical padding, and the least gap between a
    /// row's label and its value.
    public static let labelRowVerticalPadding: CGFloat = 8
    public static let labelRowMinGap: CGFloat = 12
    // Segmented control: segment height (scaled by the text size), side
    // padding, and the track's inset around the segments.
    public static let segmentHeight: CGFloat = 24
    public static let segmentHorizontalPadding: CGFloat = 12
    public static let segmentTrackInset: CGFloat = 2
    // Empty state: glyph size (scaled) and the message's wrapping width.
    public static let emptyStateSymbolSize: CGFloat = 30
    public static let emptyStateTextWidth: CGFloat = 300
}

// MARK: - Motion

public enum WhatXMotion {
    /// Hover fills fade in and out over this.
    public static let hoverFade = Animation.easeInOut(duration: 0.18)
    /// Scale of a card or tile while pressed.
    public static let pressedScale: CGFloat = 0.98
}

// MARK: - Card

/// The reference's content card: translucent white (or faint white in dark
/// mode), 16pt continuous corners, a half-point inner edge.
public struct WhatXCardModifier: ViewModifier {
    let padding: CGFloat
    let radius: CGFloat
    let fill: Color

    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return content
            .padding(padding)
            .background(fill, in: shape)
            .overlay(shape.strokeBorder(WhatXColor.cardEdge, lineWidth: 0.5))
    }
}

public extension View {
    /// Wraps the view in a WhatX card.
    func whatXCard(
        padding: CGFloat = WhatXMetrics.cardPadding,
        radius: CGFloat = WhatXMetrics.cardRadius,
        fill: Color = WhatXColor.card
    ) -> some View {
        modifier(WhatXCardModifier(padding: padding, radius: radius, fill: fill))
    }
}

// MARK: - Separator

/// Half-point hairline in the separator colour, replacing Divider().
public struct WhatXSeparator: View {
    public init() {}

    public var body: some View {
        Rectangle()
            .fill(WhatXColor.separator)
            .frame(height: 0.5)
    }
}

// MARK: - Section label

public extension View {
    /// Small uppercase label above a group of values.
    func whatXSectionLabel() -> some View {
        self
            .whatXFont(.caption)
            .foregroundStyle(WhatXColor.text2)
    }
}

// MARK: - Pill

/// Capsule status badge: tinted fill, coloured 11.5 semibold text (22pt
/// high, monospaced digits), optional symbol.
public struct WhatXPill: View {
    @Environment(\.fontScale) private var fontScale
    let text: String
    let systemImage: String?
    let foreground: Color
    let tint: Color
    let widthTemplate: String?

    /// `widthTemplate`: the pill is at least as wide as this text, so a live
    /// value ("9.9 W", "30.7 W") does not change its width as it updates.
    public init(_ text: String, systemImage: String? = nil, foreground: Color, tint: Color, widthTemplate: String? = nil) {
        self.text = text
        self.systemImage = systemImage
        self.foreground = foreground
        self.tint = tint
        self.widthTemplate = widthTemplate
    }

    /// The grey pill of an idle row ("Idle").
    public static func muted(_ text: String) -> WhatXPill {
        WhatXPill(text, foreground: WhatXColor.text2, tint: WhatXColor.fill)
    }

    public var body: some View {
        HStack(spacing: 4) {
            if let systemImage {
                Image(systemName: systemImage)
                    .scaledFont(size: 9.5, weight: .bold)
            }
            ZStack {
                if let widthTemplate {
                    Text(widthTemplate)
                        .whatXFont(.small, weight: .semibold)
                        .monospacedDigit()
                        .lineLimit(1)
                        .hidden()
                }
                Text(text)
                    .whatXFont(.small, weight: .semibold)
                    .monospacedDigit()
                    .lineLimit(1)
            }
        }
        .foregroundStyle(foreground)
        .monospacedDigit()
        .padding(.horizontal, 9)
        .frame(minHeight: 22 * fontScale)
        .background(tint, in: Capsule())
    }
}

// MARK: - Icon tile

/// Rounded square holding an SF Symbol on a tinted fill. The reference uses
/// these to say what kind of connection a card is about at a glance.
public struct WhatXIconTile: View {
    @Environment(\.fontScale) private var fontScale
    let systemImage: String
    let foreground: Color
    let tint: Color
    let size: CGFloat

    public init(systemImage: String, foreground: Color, tint: Color, size: CGFloat = 32) {
        self.systemImage = systemImage
        self.foreground = foreground
        self.tint = tint
        self.size = size
    }

    /// The grey tile of an idle row: neutral fill, text2 glyph.
    public static func muted(systemImage: String, size: CGFloat = 32) -> WhatXIconTile {
        WhatXIconTile(systemImage: systemImage, foreground: WhatXColor.text2, tint: WhatXColor.fill, size: size)
    }

    public var body: some View {
        let side = size * max(1, fontScale)
        RoundedRectangle(cornerRadius: WhatXMetrics.tileRadius * side / 36, style: .continuous)
            .fill(tint)
            .frame(width: side, height: side)
            .overlay {
                Image(systemName: systemImage)
                    .scaledFont(size: size * 0.48, weight: .semibold)
                    .foregroundStyle(foreground)
            }
            .accessibilityHidden(true)
    }
}

// MARK: - Buttons

/// Round icon-only button (30pt) that shows the neutral fill on hover/press.
public struct WhatXIconButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        WhatXIconButtonBody(configuration: configuration)
    }
}

private struct WhatXIconButtonBody: View {
    @Environment(\.fontScale) private var fontScale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isHovered = false
    let configuration: ButtonStyleConfiguration

    var body: some View {
        let side = 28 * max(1, fontScale)
        configuration.label
            .frame(minWidth: side, minHeight: side)
            .background(
                Capsule().fill(isHovered || configuration.isPressed ? WhatXColor.fill : .clear)
            )
            .contentShape(Capsule())
            .onHover { isHovered = $0 }
            .animation(reduceMotion ? nil : WhatXMotion.hoverFade, value: isHovered)
    }
}

/// Capsule text button on the neutral fill (the reference's `.btn`). Pass
/// `quiet: true` for the transparent variant used for "Back"-style actions.
public struct WhatXCapsuleButtonStyle: ButtonStyle {
    let quiet: Bool

    public init(quiet: Bool = false) {
        self.quiet = quiet
    }

    public func makeBody(configuration: Configuration) -> some View {
        WhatXCapsuleButtonBody(configuration: configuration, quiet: quiet)
    }
}

private struct WhatXCapsuleButtonBody: View {
    @Environment(\.fontScale) private var fontScale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isHovered = false
    let configuration: ButtonStyleConfiguration
    let quiet: Bool

    var body: some View {
        configuration.label
            .whatXFont(.detail, weight: .medium)
            .foregroundStyle(quiet ? WhatXColor.text2 : Color.primary)
            .padding(.horizontal, quiet ? 6 : 11)
            .frame(minHeight: 26 * fontScale)
            .background(Capsule().fill(background))
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(Capsule())
            .onHover { isHovered = $0 }
            .animation(reduceMotion ? nil : WhatXMotion.hoverFade, value: isHovered)
    }

    private var background: Color {
        if quiet {
            return isHovered || configuration.isPressed ? WhatXColor.fill : .clear
        }
        return WhatXColor.fill
    }
}

/// Filled blue capsule for the one main action in a card (e.g. "Update"):
/// onFill 12.5 medium label (white in light, near-black in dark, so it keeps
/// contrast on the lighter dark-mode blue), 27pt tall, 12pt side padding.
/// Pass `fill: WhatXColor.red` for the red variant (e.g. Record).
public struct WhatXProminentButtonStyle: ButtonStyle {
    let fill: Color

    public init(fill: Color = WhatXColor.blue) {
        self.fill = fill
    }

    public func makeBody(configuration: Configuration) -> some View {
        WhatXProminentButtonBody(configuration: configuration, fill: fill)
    }
}

private struct WhatXProminentButtonBody: View {
    @Environment(\.fontScale) private var fontScale
    @Environment(\.isEnabled) private var isEnabled
    let configuration: ButtonStyleConfiguration
    let fill: Color

    var body: some View {
        configuration.label
            .whatXFont(.detail, weight: .medium)
            .foregroundStyle(WhatXColor.onFill)
            .padding(.horizontal, 12)
            .frame(minHeight: 27 * fontScale)
            .background(Capsule().fill(fill))
            .opacity(!isEnabled ? 0.45 : (configuration.isPressed ? 0.75 : 1))
            .contentShape(Capsule())
    }
}

// MARK: - Tray

public extension View {
    /// Groups icon buttons on one neutral capsule, as in the reference header.
    /// Lay the buttons out in an HStack with spacing 2.
    func whatXTray() -> some View {
        self
            .padding(3)
            .background(WhatXColor.fill, in: Capsule())
    }
}

// MARK: - Settings group

/// A titled group of rows on a card, each row separated by a hairline: the
/// reference's settings layout.
public struct WhatXGroup<Content: View>: View {
    let title: String?
    let content: Content

    public init(_ title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let title {
                Text(title)
                    .whatXFont(.small, weight: .semibold)
                    .foregroundStyle(WhatXColor.text2)
                    .padding(.horizontal, 4)
            }
            VStack(alignment: .leading, spacing: 0) {
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .whatXCard(padding: 0, radius: WhatXMetrics.groupRadius)
        }
    }
}

/// One row inside a WhatXGroup. Draws its own top hairline unless it is the
/// first row.
public struct WhatXGroupRow<Content: View>: View {
    let isFirst: Bool
    let content: Content

    public init(isFirst: Bool = false, @ViewBuilder content: () -> Content) {
        self.isFirst = isFirst
        self.content = content()
    }

    public var body: some View {
        VStack(spacing: 0) {
            if !isFirst {
                WhatXSeparator()
            }
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
        }
    }
}

/// A settings row: the title over a caption in secondary text on the left, a
/// small switch on the right (WhatX design guide: "switches on the right").
public struct WhatXSwitchRow: View {
    let title: String
    let caption: String
    @Binding var isOn: Bool
    let disabled: Bool

    public init(_ title: String, caption: String, isOn: Binding<Bool>, disabled: Bool = false) {
        self.title = title
        self.caption = caption
        self._isOn = isOn
        self.disabled = disabled
    }

    public var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .whatXFont(.body)
                    .foregroundStyle(disabled ? WhatXColor.text2 : Color.primary)
                Text(caption)
                    .whatXFont(.small)
                    .foregroundStyle(WhatXColor.text2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // The text flips the switch too, as a Toggle's own label would.
            .contentShape(Rectangle())
            .onTapGesture {
                if !disabled { isOn.toggle() }
            }
            .accessibilityHidden(true)
            Spacer(minLength: 0)
            Toggle(title, isOn: $isOn)
                .toggleStyle(.switch)
                .controlSize(.small)
                .labelsHidden()
                .disabled(disabled)
                .accessibilityHint(caption)
        }
    }
}

// MARK: - Popover header and footer

/// The app's icon in the popover header: a dark rounded square with the
/// app's glyph in white. Looks the same in light and dark mode.
public struct WhatXAppIconTile: View {
    @Environment(\.fontScale) private var fontScale
    let glyph: Image

    public init(glyph: Image) {
        self.glyph = glyph
    }

    public var body: some View {
        let side = 32 * max(1, fontScale)
        let shape = RoundedRectangle(cornerRadius: 8 * side / 32, style: .continuous)
        shape
            .fill(
                LinearGradient(
                    colors: [Color(red: 0x3a / 255, green: 0x3a / 255, blue: 0x40 / 255),
                             Color(red: 0x1c / 255, green: 0x1c / 255, blue: 0x20 / 255)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .overlay(shape.strokeBorder(Color.white.opacity(0.25), lineWidth: 0.5))
            .overlay {
                glyph
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(.white)
                    .frame(width: 17 * side / 32, height: 17 * side / 32)
            }
            .frame(width: side, height: side)
            .accessibilityHidden(true)
    }
}

/// A full-width menu row inside the popover's footer card: 34pt tall, fill on
/// hover (the card clips it to its corners). Lay the label out as
/// WhatXMenuRowIcon, 10 gap, title (body), trailing text (detail, text2).
public struct WhatXMenuRowButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        WhatXMenuRowBody(configuration: configuration)
    }
}

private struct WhatXMenuRowBody: View {
    @Environment(\.fontScale) private var fontScale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isHovered = false
    let configuration: ButtonStyleConfiguration

    var body: some View {
        configuration.label
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 34 * max(1, fontScale), alignment: .leading)
            .background(isHovered || configuration.isPressed ? WhatXColor.fill : .clear)
            .contentShape(Rectangle())
            .onHover { isHovered = $0 }
            .animation(reduceMotion ? nil : WhatXMotion.hoverFade, value: isHovered)
    }
}

/// The leading symbol of a footer menu row: 13pt glyph in text2, in a 16pt
/// slot so the title lines up whatever the glyph's width.
public struct WhatXMenuRowIcon: View {
    @Environment(\.fontScale) private var fontScale
    let systemImage: String

    public init(systemImage: String) {
        self.systemImage = systemImage
    }

    public var body: some View {
        Image(systemName: systemImage)
            .scaledFont(size: 13)
            .foregroundStyle(WhatXColor.text2)
            .frame(width: 16 * fontScale)
            .accessibilityHidden(true)
    }
}

public extension View {
    /// A card that holds full-width rows (idle ports, footer menu rows):
    /// row-card radius, card fill and edge, 4pt above and below the rows, and
    /// clipped so a row's hover fill stays inside the corners.
    func whatXRowGroupCard() -> some View {
        let shape = RoundedRectangle(cornerRadius: WhatXMetrics.rowCardRadius, style: .continuous)
        return self
            .padding(.vertical, 4)
            .background(WhatXColor.card)
            .clipShape(shape)
            .overlay(shape.strokeBorder(WhatXColor.cardEdge, lineWidth: 0.5))
    }
}

// MARK: - Popover tiles, graph and section cards

/// The family's popover card: row-card radius, card fill and edge. Empty
/// (no reading): no fill, a 1 pt separator-colour outline, as in WhatGPU.
public extension View {
    func whatXPopoverCard(empty: Bool = false) -> some View {
        let shape = RoundedRectangle(cornerRadius: WhatXMetrics.rowCardRadius, style: .continuous)
        return self
            .background(empty ? Color.clear : WhatXColor.card, in: shape)
            .overlay(shape.strokeBorder(empty ? WhatXColor.separator : WhatXColor.cardEdge, lineWidth: empty ? 1 : 0.5))
    }
}

/// One tile of the popover's 2 x 2 grid: a coloured round icon, then label,
/// value and a one-line detail. Empty: outline card, grey icon, and a
/// regular-weight grey value.
public struct WhatXMetricTile: View {
    @Environment(\.fontScale) private var fontScale
    let symbol: String
    let color: Color
    let title: String
    let value: String
    let detail: String
    let empty: Bool

    public init(symbol: String, color: Color, title: String, value: String, detail: String, empty: Bool = false) {
        self.symbol = symbol
        self.color = color
        self.title = title
        self.value = value
        self.detail = detail
        self.empty = empty
    }

    public var body: some View {
        let disc = WhatXMetrics.tileIconDisc * max(1, fontScale)
        // Text starts a fixed 10 pt under the icon; spare height goes below.
        VStack(alignment: .leading, spacing: 0) {
            Image(systemName: symbol)
                .scaledFont(size: WhatXMetrics.tileGlyph, weight: .semibold)
                .foregroundStyle(empty ? WhatXColor.text2 : WhatXColor.onFill)
                .frame(width: disc, height: disc)
                .background(empty ? WhatXColor.fill : color, in: Circle())
                .accessibilityHidden(true)
                .padding(.bottom, 10)
            VStack(alignment: .leading, spacing: -1) {
                Text(title)
                    .whatXFont(.detail)
                    .foregroundStyle(WhatXColor.text2)
                Text(value)
                    .whatXFont(.value, weight: empty ? .regular : nil)
                    .foregroundStyle(empty ? WhatXColor.text2 : Color.primary)
                // One line, truncating: the type scale has no shrink-to-fit.
                Text(detail)
                    .whatXFont(.detail)
                    .foregroundStyle(WhatXColor.text2)
                    .lineLimit(1)
                    .padding(.top, 1)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: WhatXMetrics.tileMinContentHeight, alignment: .topLeading)
        .padding(WhatXMetrics.tilePadding)
        .whatXPopoverCard(empty: empty)
        .accessibilityElement(children: .combine)
    }
}

/// Line and area chart of recent values, scaled to max(values, floor).
public struct WhatXSparkline: View {
    let values: [Double]
    let floor: Double
    let line: Color
    let area: Color

    public init(values: [Double], floor: Double = 1, line: Color, area: Color) {
        self.values = values
        self.floor = floor
        self.line = line
        self.area = area
    }

    public var body: some View {
        GeometryReader { geometry in
            let points = Self.points(values: values, floor: floor, in: geometry.size)
            if let first = points.first, let last = points.last, points.count >= 2 {
                ZStack {
                    Path { path in
                        path.move(to: CGPoint(x: first.x, y: geometry.size.height))
                        points.forEach { path.addLine(to: $0) }
                        path.addLine(to: CGPoint(x: last.x, y: geometry.size.height))
                        path.closeSubpath()
                    }
                    .fill(area)
                    Path { path in
                        path.move(to: first)
                        points.dropFirst().forEach { path.addLine(to: $0) }
                    }
                    .stroke(line, style: StrokeStyle(lineWidth: WhatXMetrics.sparklineLineWidth, lineJoin: .round))
                }
            }
        }
        // The card around it carries the spoken summary.
        .accessibilityHidden(true)
    }

    /// Points spread evenly across the width; the highest of the values and
    /// the floor sits 2 pt under the top, zero 2 pt above the bottom. Values
    /// are clamped into that range, and all-zero input stays on the baseline.
    nonisolated public static func points(values: [Double], floor: Double, in size: CGSize) -> [CGPoint] {
        guard values.count >= 2 else { return [] }
        let top = max(values.max() ?? 0, floor)
        let step = size.width / CGFloat(values.count - 1)
        return values.enumerated().map { index, value in
            let ratio = top > 0 ? min(1, max(0, value / top)) : 0
            return CGPoint(x: CGFloat(index) * step, y: size.height - 2 - CGFloat(ratio) * (size.height - 4))
        }
    }
}

/// A popover card's bold heading line, with an optional trailing view.
public struct WhatXCardHeading<Accessory: View>: View {
    let title: String
    let accessory: Accessory

    public init(_ title: String, @ViewBuilder accessory: () -> Accessory = { EmptyView() }) {
        self.title = title
        self.accessory = accessory()
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .whatXFont(.heading)
            Spacer(minLength: 8)
            accessory
        }
        .padding(.horizontal, WhatXMetrics.rowCardPadding)
        .padding(.top, WhatXMetrics.cardHeadingTop)
        .padding(.bottom, WhatXMetrics.cardHeadingBottom)
    }
}

// MARK: - Popover surface

public extension View {
    /// The popover's backing surface, in a 24pt continuous rounded rect.
    /// macOS 26+: Liquid Glass with the surface tint (about 3/4 opaque)
    /// layered under the content, so a dark desktop does not bleed through
    /// and make text hard to read (issue #1). Below macOS 26: the regular
    /// material. The glass API is never called below macOS 26.
    ///
    /// Pass `inWindow: true` when the same content is hosted in a regular
    /// titled window: the window is square, so it keeps the plain thick
    /// material edge to edge instead.
    @ViewBuilder
    func whatXPopoverSurface(inWindow: Bool = false) -> some View {
        let shape = RoundedRectangle(cornerRadius: WhatXMetrics.popoverRadius, style: .continuous)
        // glassEffect is in the macOS 26 SDK only (Swift 6.2 compilers), so
        // older toolchains, such as the public mirror's, skip it at compile time.
        if inWindow {
            self.background(.thickMaterial)
        } else {
            #if compiler(>=6.2)
            if #available(macOS 26.0, *) {
                self
                    .background(WhatXColor.surface, in: shape)
                    .glassEffect(.regular, in: shape)
            } else {
                self.background(.regularMaterial, in: shape)
            }
            #else
            self.background(.regularMaterial, in: shape)
            #endif
        }
    }
}

// MARK: - Pressable card

/// A tappable card: card fill with a 0.5pt inner edge, the neutral fill fading
/// in on hover (0.18s), and a 0.98 scale while pressed. Reduce Motion drops
/// the scale and the fades.
public struct WhatXPressableCardStyle: ButtonStyle {
    let radius: CGFloat
    let padding: CGFloat

    public init(
        radius: CGFloat = WhatXMetrics.rowCardRadius,
        padding: CGFloat = WhatXMetrics.rowCardPadding
    ) {
        self.radius = radius
        self.padding = padding
    }

    public func makeBody(configuration: Configuration) -> some View {
        WhatXPressableCardBody(configuration: configuration, radius: radius, padding: padding)
    }
}

private struct WhatXPressableCardBody: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isHovered = false
    let configuration: ButtonStyleConfiguration
    let radius: CGFloat
    let padding: CGFloat

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        configuration.label
            .padding(padding)
            .background(shape.fill(WhatXColor.card))
            .overlay(shape.fill(isHovered || configuration.isPressed ? WhatXColor.fill : .clear))
            .overlay(shape.strokeBorder(WhatXColor.cardEdge, lineWidth: 0.5))
            .contentShape(shape)
            .scaleEffect(configuration.isPressed && !reduceMotion ? WhatXMotion.pressedScale : 1)
            .onHover { isHovered = $0 }
            .animation(reduceMotion ? nil : WhatXMotion.hoverFade, value: isHovered)
            .animation(reduceMotion ? nil : WhatXMotion.hoverFade, value: configuration.isPressed)
    }
}

// MARK: - Grouped compact rows

/// One 34pt line inside a grouped card (e.g. an idle port): full-width
/// hairline above every line but the first, neutral fill fading in on hover.
public struct WhatXCompactRowButtonStyle: ButtonStyle {
    let isFirst: Bool

    public init(isFirst: Bool) {
        self.isFirst = isFirst
    }

    public func makeBody(configuration: Configuration) -> some View {
        WhatXCompactRowBody(configuration: configuration, isFirst: isFirst)
    }
}

private struct WhatXCompactRowBody: View {
    @Environment(\.fontScale) private var fontScale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isHovered = false
    let configuration: ButtonStyleConfiguration
    let isFirst: Bool

    var body: some View {
        VStack(spacing: 0) {
            if !isFirst {
                WhatXSeparator()
            }
            configuration.label
                .padding(.horizontal, 12)
                .frame(
                    maxWidth: .infinity,
                    minHeight: WhatXMetrics.compactRowHeight * max(1, fontScale),
                    alignment: .leading
                )
                .background(isHovered || configuration.isPressed ? WhatXColor.fill : .clear)
                .contentShape(Rectangle())
        }
        .onHover { isHovered = $0 }
        .animation(reduceMotion ? nil : WhatXMotion.hoverFade, value: isHovered)
    }
}

// MARK: - Grouped card (WhatX design guide: header plus label/value rows
// separated by hairlines)

/// A titled card of rows: `WhatXCardHeading`, then each row with a hairline
/// above it. Used by the port detail view; matches the popover's Ports card.
public struct WhatXGroupedCard<Accessory: View, Content: View>: View {
    let title: String
    let accessory: Accessory
    let content: Content

    public init(
        _ title: String,
        @ViewBuilder accessory: () -> Accessory = { EmptyView() },
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.accessory = accessory()
        self.content = content()
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: WhatXMetrics.rowCardRadius, style: .continuous)
        VStack(alignment: .leading, spacing: 0) {
            WhatXCardHeading(title) { accessory }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipShape(shape)
        .whatXPopoverCard()
    }
}

/// One row of a `WhatXGroupedCard`: the label on the left in secondary
/// text, the value on the right, a hairline above. The value wraps to a
/// second line, right-aligned, when it is too long for one.
public struct WhatXLabelRow<Value: View>: View {
    let label: String
    let annotation: String?
    let annotationHelp: String
    let value: Value

    public init(_ label: String, annotation: String? = nil, annotationHelp: String = "", @ViewBuilder value: () -> Value) {
        self.label = label
        self.annotation = annotation
        self.annotationHelp = annotationHelp
        self.value = value()
    }

    public var body: some View {
        VStack(spacing: 0) {
            WhatXSeparator()
            HStack(alignment: .firstTextBaseline, spacing: WhatXMetrics.labelRowMinGap) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(label)
                        .whatXFont(.body)
                        .foregroundStyle(WhatXColor.text2)
                    if let annotation {
                        Text(annotation)
                            .whatXFont(.small)
                            .foregroundStyle(WhatXColor.text2)
                            .help(annotationHelp.isEmpty ? annotation : annotationHelp)
                    }
                }
                .fixedSize()
                Spacer(minLength: 0)
                value
                    .layoutPriority(1)
            }
            .padding(.horizontal, WhatXMetrics.rowCardPadding)
            .padding(.vertical, WhatXMetrics.labelRowVerticalPadding)
        }
        .accessibilityElement(children: .combine)
    }
}

public extension WhatXLabelRow where Value == WhatXRowValueText {
    /// A text value: primary colour unless `color` is given, monospaced
    /// digits, middle truncation for `monospaced` identifiers (serials).
    init(_ label: String, value: String, color: Color? = nil, monospaced: Bool = false, annotation: String? = nil, annotationHelp: String = "") {
        self.init(label, annotation: annotation, annotationHelp: annotationHelp) {
            WhatXRowValueText(text: value, color: color, monospaced: monospaced)
        }
    }
}

/// The text on the right of a `WhatXLabelRow`.
public struct WhatXRowValueText: View {
    let text: String
    let color: Color?
    let monospaced: Bool

    public init(text: String, color: Color? = nil, monospaced: Bool = false) {
        self.text = text
        self.color = color
        self.monospaced = monospaced
    }

    public var body: some View {
        if monospaced {
            Text(text)
                .whatXFont(.body, design: .monospaced)
                .foregroundStyle(color ?? .primary)
                .lineLimit(1)
                .truncationMode(.middle)
        } else {
            Text(text)
                .whatXFont(.body, weight: .medium)
                .foregroundStyle(color ?? .primary)
                .monospacedDigit()
                .multilineTextAlignment(.trailing)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// A note under the rows of a `WhatXGroupedCard` (an explanation or a
/// warning), with a hairline above, in the small token.
public struct WhatXCardNote: View {
    let text: String
    let systemImage: String?
    let color: Color

    public init(_ text: String, systemImage: String? = nil, color: Color = WhatXColor.text2) {
        self.text = text
        self.systemImage = systemImage
        self.color = color
    }

    public var body: some View {
        VStack(spacing: 0) {
            WhatXSeparator()
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .scaledFont(size: 11, weight: .medium)
                }
                Text(text)
                    .whatXFont(.small)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, WhatXMetrics.rowCardPadding)
            .padding(.vertical, WhatXMetrics.labelRowVerticalPadding)
        }
    }
}

/// A full-width row of a `WhatXGroupedCard` for content that is not a
/// label and value (pills, bars, a plugin's own row), with a hairline above.
public struct WhatXCardRow<Content: View>: View {
    let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        VStack(spacing: 0) {
            WhatXSeparator()
            content
                .whatXCardRowPadding()
        }
    }
}

/// A clickable `WhatXCardRow`: the padding sits inside the button's label,
/// so the whole row, edge to edge, is the click target.
public struct WhatXCardButtonRow<Label: View>: View {
    let action: () -> Void
    let label: Label

    public init(action: @escaping () -> Void, @ViewBuilder label: () -> Label) {
        self.action = action
        self.label = label()
    }

    public var body: some View {
        VStack(spacing: 0) {
            WhatXSeparator()
            Button(action: action) {
                label
                    .whatXCardRowPadding()
                    .contentShape(Rectangle())
            }
            .buttonStyle(WhatXCardRowButtonStyle())
        }
    }
}

/// The neutral fill fades in behind a clickable card row on hover and press.
private struct WhatXCardRowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        WhatXCardRowButtonBody(configuration: configuration)
    }
}

private struct WhatXCardRowButtonBody: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isHovered = false
    let configuration: ButtonStyleConfiguration

    var body: some View {
        configuration.label
            .background(isHovered || configuration.isPressed ? WhatXColor.fill : .clear)
            .onHover { isHovered = $0 }
            .animation(reduceMotion ? nil : WhatXMotion.hoverFade, value: isHovered)
    }
}

private extension View {
    func whatXCardRowPadding() -> some View {
        self
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, WhatXMetrics.rowCardPadding)
            .padding(.vertical, WhatXMetrics.labelRowVerticalPadding)
    }
}

/// One figure under a `WhatXSparklineCard`'s graph: a label over a value.
public struct WhatXGraphColumn: Equatable, Sendable {
    public let label: String
    public let value: String

    public init(label: String, value: String) {
        self.label = label
        self.value = value
    }
}

/// The graph card of the popover and the detail view: a heading with the
/// average, a sparkline, a hairline, then a row of figures. `note` shows over
/// the graph (for example "Disconnected" on a port that lost its device).
public struct WhatXSparklineCard: View {
    @Environment(\.fontScale) private var fontScale
    let title: String
    let average: String
    let values: [Double]
    let floor: Double
    let line: Color
    let area: Color
    let columns: [WhatXGraphColumn]
    let note: String?
    let accessibilityLabel: String

    public init(
        title: String,
        average: String,
        values: [Double],
        floor: Double,
        line: Color,
        area: Color,
        columns: [WhatXGraphColumn],
        note: String? = nil,
        accessibilityLabel: String
    ) {
        self.title = title
        self.average = average
        self.values = values
        self.floor = floor
        self.line = line
        self.area = area
        self.columns = columns
        self.note = note
        self.accessibilityLabel = accessibilityLabel
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .whatXFont(.heading)
                Spacer(minLength: 8)
                Text(average)
                    .whatXFont(.title)
                    .monospacedDigit()
            }
            WhatXSparkline(values: values, floor: floor, line: line, area: area)
                .frame(height: WhatXMetrics.sparklineHeight * max(1, fontScale))
                .overlay {
                    if let note {
                        Text(note)
                            .whatXFont(.small)
                            .foregroundStyle(WhatXColor.text2)
                    }
                }
            WhatXSeparator()
                .padding(.top, 2)
            HStack(alignment: .top, spacing: 8) {
                ForEach(Array(columns.enumerated()), id: \.offset) { _, column in
                    VStack(alignment: .leading, spacing: 1) {
                        Text(column.label)
                            .whatXFont(.detail)
                            .foregroundStyle(WhatXColor.text2)
                        Text(column.value)
                            .whatXFont(.value)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.bottom, 2)
        }
        .padding(WhatXMetrics.tilePadding)
        .whatXPopoverCard()
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityLabel)
    }
}

// MARK: - Segmented control (WhatX design guide, Window pattern: "toolbar with
// title, subtitle and a segmented tab control")

/// One segment of a `WhatXSegmentedControl`.
public struct WhatXSegment<Value: Hashable>: Identifiable {
    public let value: Value
    public let title: String
    public var id: Value { value }

    public init(value: Value, title: String) {
        self.value = value
        self.title = title
    }
}

/// Capsule segments on the neutral fill track; the selected one sits on a
/// raised thumb. Used for window tabs and for range pickers.
public struct WhatXSegmentedControl<Value: Hashable>: View {
    @Environment(\.fontScale) private var fontScale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var thumbSpace
    @Binding var selection: Value
    let title: String
    let segments: [WhatXSegment<Value>]

    /// `title` names the group for VoiceOver ("Range", "Flight Recorder View").
    public init(_ title: String, selection: Binding<Value>, segments: [WhatXSegment<Value>]) {
        self.title = title
        self._selection = selection
        self.segments = segments
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(segments) { segment in
                segmentButton(segment)
            }
        }
        .padding(WhatXMetrics.segmentTrackInset)
        .background(WhatXColor.fill, in: Capsule())
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }

    private func segmentButton(_ segment: WhatXSegment<Value>) -> some View {
        let isSelected = segment.value == selection
        return Button {
            withAnimation(reduceMotion ? nil : WhatXMotion.hoverFade) {
                selection = segment.value
            }
        } label: {
            // One weight for both states, so selecting does not change widths.
            Text(segment.title)
                .whatXFont(.detail, weight: .medium)
                .foregroundStyle(isSelected ? WhatXColor.text : WhatXColor.text2)
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, WhatXMetrics.segmentHorizontalPadding)
                .frame(minHeight: WhatXMetrics.segmentHeight * fontScale)
                .background {
                    if isSelected {
                        Capsule()
                            .fill(WhatXColor.segmentThumb)
                            .shadow(color: .black.opacity(0.12), radius: 1, y: 0.5)
                            .matchedGeometryEffect(id: "thumb", in: thumbSpace)
                    }
                }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(segment.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Menu picker

/// A pop-up choice drawn as a capsule on the neutral fill: the title in
/// secondary text, then the chosen option and a chevron ("Range 8h ⌄"). Sizes
/// to its text, so a long option is never cut off.
public struct WhatXMenuPicker<Value: Hashable>: View {
    @Binding var selection: Value
    let title: String
    let options: [WhatXSegment<Value>]

    public init(_ title: String, selection: Binding<Value>, options: [WhatXSegment<Value>]) {
        self.title = title
        self._selection = selection
        self.options = options
    }

    // The caller keeps the selection among the options.
    private var selectedTitle: String {
        options.first { $0.value == selection }?.title ?? ""
    }

    public var body: some View {
        Menu {
            Picker(title, selection: $selection) {
                ForEach(options) { option in
                    Text(option.title).tag(option.value)
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        } label: {
            HStack(spacing: 5) {
                Text(title)
                    .foregroundStyle(WhatXColor.text2)
                Text(selectedTitle)
                    .foregroundStyle(WhatXColor.text)
                Image(systemName: "chevron.down")
                    .scaledFont(size: 9, weight: .semibold)
                    .foregroundStyle(WhatXColor.text2)
            }
            .lineLimit(1)
            .whatXCapsuleLabel()
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .accessibilityLabel(title)
        .accessibilityValue(selectedTitle)
    }
}

/// The capsule look of `WhatXCapsuleButtonStyle` for a menu's label (a menu
/// cannot take a custom button style): detail medium text on the neutral fill.
public extension View {
    func whatXCapsuleLabel() -> some View {
        modifier(WhatXCapsuleLabel())
    }
}

private struct WhatXCapsuleLabel: ViewModifier {
    @Environment(\.fontScale) private var fontScale

    func body(content: Content) -> some View {
        content
            .whatXFont(.detail, weight: .medium)
            .padding(.horizontal, 11)
            .frame(minHeight: 26 * fontScale)
            .background(WhatXColor.fill, in: Capsule())
            .contentShape(Capsule())
    }
}

// MARK: - Empty state

/// What a list or chart shows when it has nothing yet: a glyph, a title and
/// a message in secondary text, and an optional action, centred in the space.
public struct WhatXEmptyState: View {
    let systemImage: String
    let title: String
    let message: String?
    let actionTitle: String?
    let action: (() -> Void)?

    public init(
        systemImage: String,
        title: String,
        message: String? = nil,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.systemImage = systemImage
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        VStack(spacing: 8) {
            Image(systemName: systemImage)
                .scaledFont(size: WhatXMetrics.emptyStateSymbolSize, weight: .regular)
                .foregroundStyle(WhatXColor.text2)
                .accessibilityHidden(true)
            Text(title)
                .whatXFont(.heading)
                .foregroundStyle(WhatXColor.text)
            if let message {
                Text(message)
                    .whatXFont(.body)
                    .foregroundStyle(WhatXColor.text2)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: WhatXMetrics.emptyStateTextWidth)
            }
            if Self.showsAction(title: actionTitle, hasAction: action != nil), let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(WhatXCapsuleButtonStyle())
                    .padding(.top, 4)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// The action button shows only with a non-empty title and an action.
    nonisolated public static func showsAction(title: String?, hasAction: Bool) -> Bool {
        guard let title, !title.isEmpty else { return false }
        return hasAction
    }
}
