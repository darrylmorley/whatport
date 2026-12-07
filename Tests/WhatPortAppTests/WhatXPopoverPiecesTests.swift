import CoreGraphics
import Testing
import WhatPortAppKit

// Pins the popover pieces shared with WhatGPU (Tile, Sparkline, CardHeading).
// The values are copied from WhatGPU's PopoverView/Controls; a change here
// has to be made in the family at once.
@Suite struct WhatXPopoverPiecesTests {
    @Test func metricTileMatchesWhatGPU() {
        #expect(WhatXMetrics.tileIconDisc == 34)
        #expect(WhatXMetrics.tileGlyph == 16)
        #expect(WhatXMetrics.tilePadding == 12)
        #expect(WhatXMetrics.tileMinContentHeight == 88)
        #expect(WhatXMetrics.tileGridSpacing == 8)
    }

    @Test func sparklineAndHeadingMatchWhatGPU() {
        #expect(WhatXMetrics.sparklineHeight == 40)
        #expect(WhatXMetrics.sparklineLineWidth == 2)
        #expect(WhatXMetrics.cardHeadingTop == 10)
        #expect(WhatXMetrics.cardHeadingBottom == 6)
    }

    // GroupedCard (WhatX design guide): label/value rows under a heading,
    // hairlines between, the same padding as the popover's compact rows.
    @Test func groupedCardRowsMatchTheCompactRows() {
        #expect(WhatXMetrics.labelRowVerticalPadding == 8)
        #expect(WhatXMetrics.labelRowMinGap == 12)
    }

    @Test func sparklineSpreadsPointsAcrossTheWidth() {
        let points = WhatXSparkline.points(values: [0, 5, 10], floor: 1, in: CGSize(width: 100, height: 44))
        #expect(points.map(\.x) == [0, 50, 100])
        // 2 pt inset at the bottom, the top value 2 pt under the top edge.
        #expect(points.map(\.y) == [42, 22, 2])
    }

    @Test func sparklineScalesToTheFloorWhenValuesAreSmall() {
        let points = WhatXSparkline.points(values: [1, 1], floor: 4, in: CGSize(width: 10, height: 44))
        #expect(points.map(\.y) == [32, 32])
    }

    // Review finding: all-zero values with a zero floor divided 0 by 0.
    @Test func sparklineStaysOnTheBaselineWhenEverythingIsZero() {
        let points = WhatXSparkline.points(values: [0, 0], floor: 0, in: CGSize(width: 10, height: 44))
        #expect(points.map(\.y) == [42, 42])
    }

    // Review finding: a negative reading drew below the graph's frame.
    @Test func sparklineClampsValuesIntoTheFrame() {
        let points = WhatXSparkline.points(values: [-5, 20], floor: 10, in: CGSize(width: 10, height: 44))
        #expect(points.map(\.y) == [42, 2])
    }

    @Test func sparklineNeedsTwoValues() {
        #expect(WhatXSparkline.points(values: [3], floor: 1, in: CGSize(width: 10, height: 10)).isEmpty)
        #expect(WhatXSparkline.points(values: [], floor: 1, in: CGSize(width: 10, height: 10)).isEmpty)
    }
}

// The window toolbar's segmented control (WhatX guide, Window pattern).
@Suite struct WhatXSegmentedControlTests {
    @Test func segmentsAreCapsulesOnTheNeutralTrack() {
        #expect(WhatXMetrics.segmentHeight == 24)
        #expect(WhatXMetrics.segmentHorizontalPadding == 12)
        #expect(WhatXMetrics.segmentTrackInset == 2)
    }

    @Test func aSegmentIsIdentifiedByItsValue() {
        let segment = WhatXSegment(value: 3, title: "Health")
        #expect(segment.id == 3)
        #expect(segment.title == "Health")
    }
}

// One empty state for every Flight Recorder tab.
@Suite struct WhatXEmptyStateTests {
    @Test func theActionShowsOnlyWithBothATitleAndAnAction() {
        #expect(WhatXEmptyState.showsAction(title: "Show All Events", hasAction: true))
        #expect(!WhatXEmptyState.showsAction(title: nil, hasAction: true))
        #expect(!WhatXEmptyState.showsAction(title: "Show All Events", hasAction: false))
        #expect(!WhatXEmptyState.showsAction(title: "", hasAction: true))
    }
}
