// The two lines of a connected port's row in the popover's Ports card.
// The second line is short so it stays on one line: the link generation
// is in the Fastest Link tile and the detail view.
struct PortRowText: Equatable {
    let title: String
    let subtitle: String

    // A named device is the title, with "Port N · speed" under it (or the
    // summary when the port has no data link).
    // Otherwise the summary ("Charging", "Detecting…") is the title and the
    // port label sits under it. The name only counts once the port is
    // active and not detecting or negotiating, so a stale name never shows
    // mid-lifecycle (a port can stay active through a replug).
    init(deviceName: String?, isActive: Bool, isConnecting: Bool = false, portLabel: String, speed: String?, summary: String) {
        if let deviceName, isActive, !isConnecting {
            title = deviceName
            subtitle = "\(portLabel) \u{00B7} \(speed ?? summary)"
        } else {
            title = summary
            subtitle = portLabel
        }
    }
}

// The detail view's header: a named device reads as in the list row;
// otherwise the port's own name leads, with what it is doing under it.
extension PortRowText {
    static func detailHeader(deviceName: String?, isActive: Bool, isConnecting: Bool = false, portLabel: String, speed: String?, summary: String) -> PortRowText {
        if deviceName != nil, isActive, !isConnecting {
            return PortRowText(deviceName: deviceName, isActive: isActive, portLabel: portLabel, speed: speed, summary: summary)
        }
        return PortRowText(title: portLabel, subtitle: summary)
    }

    private init(title: String, subtitle: String) {
        self.title = title
        self.subtitle = subtitle
    }
}
