import Foundation

/// One part a team can pick when recording an expense, purchase request or
/// part-plan line. Prices are list-price estimates in USD at the time the
/// catalog was written; teams check the vendor before they order.
struct CatalogPart: Identifiable, Hashable {
    let id: String
    let vendor: String
    let name: String
    let sku: String
    let estimatedCents: Int
    let category: String

    init(vendor: String, name: String, sku: String = "", estimatedCents: Int, category: String) {
        self.vendor = vendor
        self.name = name
        self.sku = sku
        self.estimatedCents = max(0, estimatedCents)
        self.category = category
        self.id = vendor + "|" + name + "|" + sku
    }

    /// Secondary line in the picker: part number and category. Parts without a
    /// listed part number show the category only.
    var detail: String {
        sku.isEmpty ? category : "\(sku) · \(category)"
    }
}

/// Built-in FTC parts catalog for goBILDA, REV Robotics, AndyMark and TETRIX.
/// The manual fields still accept any part, so teams can add parts that are
/// not listed without waiting for an app update.
enum PartsCatalog {
    static let vendors: [String] = ["goBILDA", "REV Robotics", "AndyMark", "TETRIX"]

    static let all: [CatalogPart] = [
        // MARK: goBILDA
        CatalogPart(vendor: "goBILDA", name: "5203 Series Yellow Jacket Planetary Gear Motor (312 RPM, 19.2:1)",
                    sku: "5203-2402-0019", estimatedCents: 5499, category: "Motor"),
        CatalogPart(vendor: "goBILDA", name: "5203 Series Yellow Jacket Planetary Gear Motor (117 RPM, 50.9:1)",
                    sku: "5203-2402-0051", estimatedCents: 5499, category: "Motor"),
        CatalogPart(vendor: "goBILDA", name: "5203 Series Yellow Jacket Motor (6000 RPM, 1:1)",
                    sku: "5203-2402-0001", estimatedCents: 5499, category: "Motor"),
        CatalogPart(vendor: "goBILDA", name: "5203 Series Yellow Jacket Planetary Gear Motor (435 RPM, 13.7:1)",
                    sku: "5203-2402-0014", estimatedCents: 5499, category: "Motor"),
        CatalogPart(vendor: "goBILDA", name: "2000 Series Dual Mode Servo (25-2, Torque)",
                    sku: "2000-0025-0002", estimatedCents: 3699, category: "Servo"),
        CatalogPart(vendor: "goBILDA", name: "2000 Series Dual Mode Servo (25-3, Speed)",
                    sku: "2000-0025-0003", estimatedCents: 3699, category: "Servo"),
        CatalogPart(vendor: "goBILDA", name: "2000 Series 5-Turn Dual Mode Servo (25-2, Torque)",
                    sku: "2000-0025-0502", estimatedCents: 4999, category: "Servo"),
        CatalogPart(vendor: "goBILDA", name: "GripForce Mecanum Wheel Set (104mm, 4 wheels)",
                    sku: "3625-0202-0104", estimatedCents: 18999, category: "Wheels"),
        CatalogPart(vendor: "goBILDA", name: "GripForce Vector Intake Mecanum Wheel (48mm)",
                    sku: "3629-0001-0048", estimatedCents: 1699, category: "Wheels"),
        CatalogPart(vendor: "goBILDA", name: "GripForce Gecko Wheel (48mm, 8mm REX Bore)",
                    sku: "3613-4008-0048", estimatedCents: 599, category: "Wheels"),
        CatalogPart(vendor: "goBILDA", name: "96mm Omni Wheel (14mm Bore)",
                    sku: "3624-0014-0096", estimatedCents: 2499, category: "Wheels"),
        CatalogPart(vendor: "goBILDA", name: "1120 Series U-Channel (1 Hole, 48mm)",
                    sku: "1120-0001-0048", estimatedCents: 499, category: "Structure"),
        CatalogPart(vendor: "goBILDA", name: "1120 Series U-Channel (2 Hole, 72mm)",
                    sku: "1120-0002-0072", estimatedCents: 599, category: "Structure"),
        CatalogPart(vendor: "goBILDA", name: "1120 Series U-Channel (8 Hole, 216mm)",
                    sku: "1120-0008-0216", estimatedCents: 1199, category: "Structure"),
        CatalogPart(vendor: "goBILDA", name: "2 Stage Viper-Slide Kit (336mm, belt-driven)",
                    sku: "3210-0003-0002", estimatedCents: 15999, category: "Linear motion"),
        CatalogPart(vendor: "goBILDA", name: "4 Stage Viper-Slide Kit (336mm, belt-driven)",
                    sku: "3210-0003-0004", estimatedCents: 22999, category: "Linear motion"),
        CatalogPart(vendor: "goBILDA", name: "4 Stage Viper-Slide Kit (240mm, belt-driven)",
                    sku: "3210-0004-0004", estimatedCents: 21999, category: "Linear motion"),
        CatalogPart(vendor: "goBILDA", name: "12V NiMH Nested Battery (3000mAh, XT30)",
                    sku: "3100-0012-0020", estimatedCents: 6499, category: "Electronics"),
        CatalogPart(vendor: "goBILDA", name: "12V Battery Charger (NiCad/NiMH, XT30)",
                    sku: "3101-0012-0001", estimatedCents: 3499, category: "Electronics"),
        CatalogPart(vendor: "goBILDA", name: "1310 Series Hyper Hub (8mm REX Bore)",
                    sku: "1310-0016-4008", estimatedCents: 799, category: "Motion"),
        CatalogPart(vendor: "goBILDA", name: "M4 Socket Head Screw Assortment Pack (550 pcs)",
                    sku: "3201-0004-0001", estimatedCents: 5499, category: "Hardware"),
        CatalogPart(vendor: "goBILDA", name: "Strafer Chassis Kit (104mm GripForce Mecanum Wheels)",
                    sku: "3209-0001-0007", estimatedCents: 69999, category: "Kit"),

        // MARK: REV Robotics
        CatalogPart(vendor: "REV Robotics", name: "Control Hub",
                    sku: "REV-31-1595", estimatedCents: 37500, category: "Control system"),
        CatalogPart(vendor: "REV Robotics", name: "Expansion Hub",
                    sku: "REV-31-1153", estimatedCents: 27500, category: "Control system"),
        CatalogPart(vendor: "REV Robotics", name: "Driver Hub",
                    sku: "REV-31-1596", estimatedCents: 27500, category: "Control system"),
        CatalogPart(vendor: "REV Robotics", name: "Driver Hub Battery",
                    sku: "REV-31-1876", estimatedCents: 2175, category: "Electronics"),
        CatalogPart(vendor: "REV Robotics", name: "12V Slim Battery (3000mAh)",
                    sku: "REV-31-1302", estimatedCents: 6000, category: "Electronics"),
        CatalogPart(vendor: "REV Robotics", name: "Battery Charger",
                    sku: "REV-31-1299", estimatedCents: 3000, category: "Electronics"),
        CatalogPart(vendor: "REV Robotics", name: "UltraPlanetary Gearbox Kit & HD Hex Motor",
                    sku: "REV-41-1600", estimatedCents: 5000, category: "Motor"),
        CatalogPart(vendor: "REV Robotics", name: "UltraPlanetary Cartridge (5:1)",
                    sku: "REV-41-1603", estimatedCents: 1250, category: "Motor"),
        CatalogPart(vendor: "REV Robotics", name: "UltraPlanetary Hardware Pack",
                    sku: "REV-41-1609", estimatedCents: 775, category: "Motor"),
        CatalogPart(vendor: "REV Robotics", name: "Core Hex Motor",
                    sku: "REV-41-1300", estimatedCents: 3200, category: "Motor"),
        CatalogPart(vendor: "REV Robotics", name: "Smart Robot Servo V2 (Balanced)",
                    sku: "REV-41-3334", estimatedCents: 3250, category: "Servo"),
        CatalogPart(vendor: "REV Robotics", name: "2m Distance Sensor",
                    sku: "REV-31-1505", estimatedCents: 3150, category: "Sensor"),
        CatalogPart(vendor: "REV Robotics", name: "Touch Sensor",
                    sku: "REV-31-1425", estimatedCents: 875, category: "Sensor"),
        CatalogPart(vendor: "REV Robotics", name: "Color Sensor V3",
                    sku: "REV-31-1557", estimatedCents: 2600, category: "Sensor"),
        CatalogPart(vendor: "REV Robotics", name: "9-Axis IMU",
                    sku: "REV-31-3332", estimatedCents: 3800, category: "Sensor"),
        CatalogPart(vendor: "REV Robotics", name: "Servo Hub",
                    sku: "REV-11-1855", estimatedCents: 9000, category: "Control system"),
        CatalogPart(vendor: "REV Robotics", name: "SPARKmini Motor Controller",
                    sku: "REV-31-1230", estimatedCents: 3500, category: "Control system"),
        CatalogPart(vendor: "REV Robotics", name: "90mm Omni Wheel (2 pack)",
                    sku: "REV-41-1190-PK2", estimatedCents: 2500, category: "Wheels"),
        CatalogPart(vendor: "REV Robotics", name: "90mm Grip Wheel",
                    sku: "REV-41-1267", estimatedCents: 650, category: "Wheels"),
        CatalogPart(vendor: "REV Robotics", name: "#25 Roller Chain (56 Link Loop)",
                    sku: "REV-41-1365", estimatedCents: 800, category: "Motion"),
        CatalogPart(vendor: "REV Robotics", name: "Mecanum Drivetrain Kit V2",
                    sku: "REV-45-2470", estimatedCents: 52000, category: "Kit"),
        CatalogPart(vendor: "REV Robotics", name: "FTC Sensor Bundle",
                    sku: "REV-45-1885", estimatedCents: 18000, category: "Kit"),

        // MARK: AndyMark
        CatalogPart(vendor: "AndyMark", name: "4 in. HD Mecanum Wheel",
                    sku: "am-3919", estimatedCents: 6500, category: "Wheels"),
        CatalogPart(vendor: "AndyMark", name: "4 in. SD Mecanum Wheel",
                    sku: "am-2626", estimatedCents: 2600, category: "Wheels"),
        CatalogPart(vendor: "AndyMark", name: "35 mm Dualie Omni Wheel (8mm round bore)",
                    sku: "am-4970", estimatedCents: 1300, category: "Wheels"),
        CatalogPart(vendor: "AndyMark", name: "35 mm Dualie Omni Wheel (5mm hex bore)",
                    sku: "am-5162", estimatedCents: 1300, category: "Wheels"),
        CatalogPart(vendor: "AndyMark", name: "3 in. Aluminum Omni Wheel",
                    sku: "am-4967", estimatedCents: 2500, category: "Wheels"),
        CatalogPart(vendor: "AndyMark", name: "6 in. HiGrip Rubber Wheel",
                    sku: "", estimatedCents: 1400, category: "Wheels"),
        CatalogPart(vendor: "AndyMark", name: "NeveRest Orbital Gearmotor (19.2:1, JST-VH-2)",
                    sku: "", estimatedCents: 3900, category: "Motor"),
        CatalogPart(vendor: "AndyMark", name: "MecanAM FTC Chassis (no wheels or motors)",
                    sku: "BTMNWNN", estimatedCents: 20900, category: "Kit"),
        CatalogPart(vendor: "AndyMark", name: "FTC Power Switch with Bracket",
                    sku: "", estimatedCents: 1700, category: "Electronics"),
        CatalogPart(vendor: "AndyMark", name: "4 in. Stealth Wheel (8mm bore)",
                    sku: "", estimatedCents: 920, category: "Wheels"),

        // MARK: TETRIX (Pitsco)
        CatalogPart(vendor: "TETRIX", name: "TETRIX MAX FTC Start Set",
                    sku: "", estimatedCents: 39900, category: "Kit"),
        CatalogPart(vendor: "TETRIX", name: "TETRIX MAX Dual-Control Set",
                    sku: "", estimatedCents: 34900, category: "Control system"),
        CatalogPart(vendor: "TETRIX", name: "TETRIX MAX TorqueNADO Motor",
                    sku: "", estimatedCents: 2999, category: "Motor"),
        CatalogPart(vendor: "TETRIX", name: "TETRIX MAX Aluminum Channel",
                    sku: "", estimatedCents: 1200, category: "Structure"),
        CatalogPart(vendor: "TETRIX", name: "TETRIX MAX Linear Slide Kit",
                    sku: "", estimatedCents: 6900, category: "Linear motion"),
    ]

    static func parts(for vendor: String) -> [CatalogPart] {
        all.filter { $0.vendor == vendor }
    }

    /// Search across part name, part number, vendor and category.
    static func search(_ query: String, vendor: String? = nil) -> [CatalogPart] {
        let term = query.trimmed.lowercased()
        return all.filter { part in
            (vendor == nil || part.vendor == vendor)
                && (term.isEmpty
                    || part.name.lowercased().contains(term)
                    || part.sku.lowercased().contains(term)
                    || part.vendor.lowercased().contains(term)
                    || part.category.lowercased().contains(term))
        }
    }

    /// Text placed in a purchase request or finance entry when a part is picked.
    static func reference(for part: CatalogPart, limit: Int = 280) -> String {
        let full = part.sku.isEmpty ? part.name : "\(part.name) · \(part.sku)"
        return String(full.prefix(limit))
    }

    /// Part number for the part plan. Parts without a manufacturer SKU fall
    /// back to the part name so the field is never left blank after a pick.
    static func partNumber(for part: CatalogPart) -> String {
        part.sku.isEmpty ? part.name : part.sku
    }

    /// Reference line placed in purchase request notes. Parts without a SKU
    /// use the part name instead of an empty "SKU:" line.
    static func purchaseNote(for part: CatalogPart) -> String {
        part.sku.isEmpty ? "Part: \(part.name)" : "SKU: \(part.sku)"
    }
}
