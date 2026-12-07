import SwiftUI
import WhatPortCore
import WhatPortAppKit

// One place for how each port protocol looks: its accent colour, soft tint and
// icon. Follows the WhatX colour meanings shared with WhatCable: data (USB and
// Thunderbolt) blue, display purple, charging green. Orange is kept for
// warnings only.
extension PortProtocol {
    var accentColor: Color {
        switch self {
        case .thunderbolt: return WhatXColor.blue
        case .displayPort: return WhatXColor.purple
        case .usbOnly: return WhatXColor.blue
        case .charging: return WhatXColor.green
        case .idle: return WhatXColor.text2
        }
    }

    var tintColor: Color {
        switch self {
        case .thunderbolt: return WhatXColor.blueTint
        case .displayPort: return WhatXColor.purpleTint
        case .usbOnly: return WhatXColor.blueTint
        case .charging: return WhatXColor.greenTint
        case .idle: return WhatXColor.fill
        }
    }

    var symbolName: String {
        switch self {
        case .thunderbolt: return "bolt.horizontal"
        case .displayPort: return "display"
        case .usbOnly: return "cable.connector"
        case .charging: return "bolt.fill"
        case .idle: return "cable.connector"
        }
    }
}

// The grey glyph on an idle port's tile. SF Symbols has no MagSafe
// connector on macOS 14 (only the iPhone battery pack), so MagSafe uses the
// outline of the bolt its active row shows.
extension PortType {
    var idleSymbolName: String {
        switch self {
        case .usbC: return "cable.connector"
        case .magSafe: return "bolt"
        }
    }
}
