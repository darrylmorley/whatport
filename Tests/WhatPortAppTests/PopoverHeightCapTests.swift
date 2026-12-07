import CoreGraphics
import Testing
@testable import WhatPort

// Review finding: the list cap (820 pt x text scale) could exceed a laptop
// screen. It is also bounded by the shortest screen's usable height, less a
// margin for the popover's arrow and inset.
@Suite struct PopoverHeightCapTests {
    @Test func theCapScalesWithTextOnATallScreen() {
        #expect(PortListView.listHeightCap(fontScale: 1.0, screenHeights: [1415]) == 820)
        #expect(PortListView.listHeightCap(fontScale: 1.4, screenHeights: [1415]) == 1148)
    }

    @Test func theShortestScreenBoundsTheCap() {
        #expect(PortListView.listHeightCap(fontScale: 1.4, screenHeights: [1415, 950]) == 950 - PortListView.screenMargin)
    }

    @Test func noScreenInfoLeavesTheScaledCap() {
        #expect(PortListView.listHeightCap(fontScale: 1.2, screenHeights: []) == 984)
    }

    // The detail view takes the list view's height, so opening a port does
    // not change the popover's size. Before the list has been measured (a
    // launch straight into a port) it uses the list's cap.
    @Test func detailViewMatchesTheListHeight() {
        #expect(PortListView.detailHeight(listHeight: 640, cap: 820) == 640)
        #expect(PortListView.detailHeight(listHeight: 0, cap: 820) == 820)
    }

    // Review finding: a Mac with one or two ports has a short list; the
    // detail view keeps its old 560 pt floor rather than shrinking with it,
    // and never passes the cap.
    @Test func detailViewNeverShrinksBelowItsOldHeight() {
        #expect(PortListView.detailHeight(listHeight: 350, cap: 820) == 560)
        #expect(PortListView.detailHeight(listHeight: 350, cap: 500) == 500)
    }

    // The list view's height is its three measured parts, or 0 until all
    // three have been measured.
    @Test func listViewHeightNeedsAllThreeParts() {
        #expect(PortListView.listViewHeight(topChrome: 150, viewport: 600, footer: 70) == 820)
        #expect(PortListView.listViewHeight(topChrome: 150, viewport: 0, footer: 70) == 0)
        #expect(PortListView.listViewHeight(topChrome: 0, viewport: 600, footer: 70) == 0)
    }
}
