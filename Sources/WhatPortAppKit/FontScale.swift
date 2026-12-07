import SwiftUI

// Font resizing for all WhatPort panels, mirroring WhatCable's approach.
//
// The user picks a multiplier in Settings (0.8x to 1.4x). Text uses the WhatX
// type tokens (`whatXFont`, WhatXType.swift), which read the multiplier from
// the environment: on screen = token size x scale, so one slider live-resizes
// text across the whole app.
//
// This lives in WhatPortAppKit (the shared layer) rather than the executable so
// the Pro plugin views (Flight Recorder, etc.) can scale too: the OSS app and
// the Pro plugins both depend on this target.

// MARK: - Store

/// Persisted font-size multiplier. 1.0 is the default; the Settings slider lets
/// users pick 0.8 to 1.4. Single source of truth, mirroring AppSettings: the
/// slider writes here and every panel reads it via the fontScale environment.
@MainActor
public final class FontScaleStore: ObservableObject {
    public static let shared = FontScaleStore()

    /// Allowed multiplier range, exposed so the Settings slider can bind to it.
    public static let range: ClosedRange<Double> = 0.8...1.4

    private enum Keys {
        static let fontSize = "app.whatport.fontSize"
    }

    @Published public var fontSize: Double {
        didSet {
            // Clamp on write so a stray value (or a future wider range) can't
            // persist something out of bounds. Re-assigning re-enters didSet.
            let clamped = min(max(fontSize, Self.range.lowerBound), Self.range.upperBound)
            if clamped != fontSize { fontSize = clamped; return }
            guard fontSize != oldValue else { return }
            UserDefaults.standard.set(fontSize, forKey: Keys.fontSize)
        }
    }

    private init() {
        // Absent key -> 1.0. double(forKey:) returns 0 for a missing key, which
        // we treat as the default rather than letting it ride through as 0.
        let stored = UserDefaults.standard.double(forKey: Keys.fontSize)
        let raw = stored > 0 ? stored : 1.0
        fontSize = min(max(raw, Self.range.lowerBound), Self.range.upperBound)
    }
}

// MARK: - Environment

private struct FontScaleKey: EnvironmentKey {
    static let defaultValue: Double = 1.0
}

public extension EnvironmentValues {
    var fontScale: Double {
        get { self[FontScaleKey.self] }
        set { self[FontScaleKey.self] = newValue }
    }
}

// MARK: - Modifiers

/// Applies a scaled explicit point size. Text uses the WhatX type tokens
/// (`whatXFont`, WhatXType.swift); this is only for icon glyphs and chart axis
/// labels, which sit outside the type scale.
public struct ScaledSizeFontModifier: ViewModifier {
    @Environment(\.fontScale) private var scale
    let size: CGFloat
    let weight: Font.Weight?
    let design: Font.Design?

    public init(size: CGFloat, weight: Font.Weight? = nil, design: Font.Design? = nil) {
        self.size = size
        self.weight = weight
        self.design = design
    }

    public func body(content: Content) -> some View {
        let scaled = size * scale
        var font: Font = design != nil ? .system(size: scaled, design: design!) : .system(size: scaled)
        if let weight { font = font.weight(weight) }
        return content.font(font)
    }
}

public extension View {
    /// Scaled replacement for `.font(.system(size:))`. Responds to the font-size slider.
    func scaledFont(size: CGFloat, weight: Font.Weight? = nil, design: Font.Design? = nil) -> some View {
        modifier(ScaledSizeFontModifier(size: size, weight: weight, design: design))
    }
}
