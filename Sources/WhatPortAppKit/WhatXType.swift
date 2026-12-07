import SwiftUI

// The WhatX family type scale: the one source of text sizes, shared with the
// other WhatX apps. Sizes are points on screen at text scale 1.0; on screen =
// token size x the Settings text scale (see FontScale.swift).
public enum WhatXType: CaseIterable, Sendable {
    case hero
    case largeTitle
    case title
    case value
    case body
    case heading
    case detail
    case small
    case caption
    case badge

    public var size: CGFloat {
        switch self {
        case .hero: return 44
        case .largeTitle: return 17
        case .title: return 15
        case .value: return 14
        case .body: return 13
        case .heading: return 13
        case .detail: return 12
        case .small: return 11
        case .caption: return 10.5
        case .badge: return 9.5
        }
    }

    public var weight: Font.Weight {
        switch self {
        case .hero, .badge: return .bold
        case .largeTitle, .title, .value, .heading, .caption: return .semibold
        case .body, .detail, .small: return .regular
        }
    }

    public var monospacedDigit: Bool { self == .value }

    /// Uppercase captions are tracked; nothing else is.
    public var tracking: CGFloat { self == .caption ? 0.2 : 0 }

    public var isUppercase: Bool { self == .caption }
}

/// Applies a type token at the current text scale. `weight` overrides the
/// token's weight only where the scale allows it (medium row values, medium
/// capsule buttons, semibold pills and sub-headings).
public struct WhatXTypeModifier: ViewModifier {
    @Environment(\.fontScale) private var scale
    let token: WhatXType
    let weight: Font.Weight?
    let design: Font.Design?

    public func body(content: Content) -> some View {
        let size = token.size * scale
        var font: Font = design.map { .system(size: size, design: $0) } ?? .system(size: size)
        font = font.weight(weight ?? token.weight)
        if token.monospacedDigit { font = font.monospacedDigit() }
        return content
            .font(font)
            .tracking(token.tracking)
            .textCase(token.isUppercase ? .uppercase : nil)
    }
}

public extension View {
    /// Sets text to a family type token. Responds to the Settings text scale.
    func whatXFont(_ token: WhatXType, weight: Font.Weight? = nil, design: Font.Design? = nil) -> some View {
        modifier(WhatXTypeModifier(token: token, weight: weight, design: design))
    }
}
