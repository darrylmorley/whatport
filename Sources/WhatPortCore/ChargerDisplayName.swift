// The charger name shown on the popover's Power In tile. Third-party
// chargers often report only a generic "pd charger" (and PortManager falls
// back to "PD charger"); that is replaced with the charger's wattage
// ("65W Charger"), or "USB-C Charger" when the wattage is unknown.
public enum ChargerDisplayName {
    private static let genericName = "pd charger"

    public static func name(for charger: ChargerInfo) -> String {
        guard charger.name.lowercased() == genericName else { return charger.name }
        let menuWatts = Int((charger.pdos.map(\.watts).max() ?? 0).rounded())
        let watts = charger.maxWatts > 0 ? charger.maxWatts : menuWatts
        return watts > 0 ? "\(watts)W Charger" : "USB-C Charger"
    }
}
