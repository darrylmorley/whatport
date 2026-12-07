import Testing
@testable import WhatPort
import WhatPortCore

// The popover lists connected ports first as cards, then idle ports grouped
// in one card. Order inside each group must stay the port manager's order,
// and a port mid-lifecycle (attach seen before the poll flips isActive) must
// count as connected, matching how its row is drawn.
@Suite struct PortListGroupingTests {
    private func port(_ id: Int, connected: Bool) -> PortState {
        PortState(id: id, uuid: "uuid-\(id)", portType: .usbC, ccConnected: connected)
    }

    @Test func activePortsComeFirstAndEachGroupKeepsItsOrder() {
        let ports = [port(1, connected: false), port(2, connected: true),
                     port(3, connected: false), port(4, connected: true)]
        let groups = PortListGroups(ports: ports, lifecyclePhases: [:])
        #expect(groups.active.map(\.id) == [2, 4])
        #expect(groups.idle.map(\.id) == [1, 3])
    }

    @Test func aPortInALifecyclePhaseCountsAsActive() {
        let ports = [port(1, connected: false), port(2, connected: false)]
        let groups = PortListGroups(ports: ports, lifecyclePhases: [2: .detecting])
        #expect(groups.active.map(\.id) == [2])
        #expect(groups.idle.map(\.id) == [1])
    }

    @Test func noPortsGivesEmptyGroups() {
        let groups = PortListGroups(ports: [], lifecyclePhases: [:])
        #expect(groups.active.isEmpty)
        #expect(groups.idle.isEmpty)
    }
}
