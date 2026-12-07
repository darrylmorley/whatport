import SwiftUI
import Testing
import WhatPortAppKit

// Pins the WhatX family type scale. The five apps share these values; a change
// here has to be made in every app at once.
@Suite struct WhatXTypeTests {
    private struct Expected {
        let token: WhatXType
        let size: CGFloat
        let weight: Font.Weight
    }

    private let expected: [Expected] = [
        Expected(token: .hero, size: 44, weight: .bold),
        Expected(token: .largeTitle, size: 17, weight: .semibold),
        Expected(token: .title, size: 15, weight: .semibold),
        Expected(token: .value, size: 14, weight: .semibold),
        Expected(token: .body, size: 13, weight: .regular),
        Expected(token: .heading, size: 13, weight: .semibold),
        Expected(token: .detail, size: 12, weight: .regular),
        Expected(token: .small, size: 11, weight: .regular),
        Expected(token: .caption, size: 10.5, weight: .semibold),
        Expected(token: .badge, size: 9.5, weight: .bold),
    ]

    @Test("The ten tokens keep the family sizes and weights")
    func tokens() {
        #expect(WhatXType.allCases.count == expected.count)
        for item in expected {
            #expect(item.token.size == item.size, "\(item.token) size")
            #expect(item.token.weight == item.weight, "\(item.token) weight")
        }
    }

    @Test("Only value uses monospaced digits; only caption is uppercase and tracked")
    func styleFlags() {
        for token in WhatXType.allCases {
            #expect(token.monospacedDigit == (token == .value), "\(token) digits")
            #expect(token.isUppercase == (token == .caption), "\(token) case")
            #expect((token.tracking != 0) == (token == .caption), "\(token) tracking")
        }
    }
}
