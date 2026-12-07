import Foundation
import IOKit

// Reads connected display names from the Type-C controllers' DisplayPort
// services. When a display is connected, the "DisplayHints" dictionary is
// populated with the monitor's EDID product name and resolution:
//
// - AppleATCDPAltModePort (parent node "atcN-dpphy"): a display on DP
//   alt-mode.
// - AppleATCDPINAdapterPort (parent node "atcN-dpinM"): a display tunnelled
//   through Thunderbolt. Seen live on macOS 27.2 (M5): a Studio Display
//   behind a TB5 dock had its hints here, while the alt-mode port's were
//   empty. The research corpus has no example with hints yet.
//
// Either parent node has a "port-number" property that maps directly to
// the physical USB-C port.

public struct RawDisplayInfo: Sendable {
    public let portNumber: Int       // physical USB-C port
    public let productName: String   // EDID product name (e.g. "LEN G34w-10")
    public let maxWidth: Int         // native horizontal resolution
    public let maxHeight: Int        // native vertical resolution
}

public enum DisplayReader {
    private static let displayPortClasses = ["AppleATCDPAltModePort", "AppleATCDPINAdapterPort"]

    public static func readDisplays() -> [RawDisplayInfo] {
        var results: [RawDisplayInfo] = []

        for className in displayPortClasses {
            withMatchingServices(className: className) { service in
                if let display = readDisplay(service) {
                    results.append(display)
                }
            }
        }

        // One port can carry several displays (a dock driving two monitors,
        // one DP-in adapter each), and the join keeps the first per port.
        // IOKit's iteration order is not a key, so sort explicitly.
        return results.sorted { ($0.portNumber, $0.productName) < ($1.portNumber, $1.productName) }
    }

    private static func readDisplay(_ service: io_service_t) -> RawDisplayInfo? {
        guard let props = ioProperties(service) else { return nil }

        let hints = ioDictionary(props["DisplayHints"])
        let productName = ioString(hints["ProductName"])
        guard !productName.isEmpty else { return nil }

        // port-number on the parent atc device tree node
        let portNumber = ioDataInt(ioParentProperty(service, key: "port-number")) ?? 0

        return RawDisplayInfo(
            portNumber: portNumber,
            productName: productName,
            maxWidth: ioInt(hints["MaxW"]),
            maxHeight: ioInt(hints["MaxH"])
        )
    }
}
