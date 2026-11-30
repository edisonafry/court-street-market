import Foundation

// Shipping and sales tax estimates for checkout.
//
// Prototype math, built to behave like the real thing:
// - Shipping uses distance zones 1–8 (the way USPS, UPS and FedEx price ground shipping), worked out from
//   the seller's and buyer's state and ZIP, plus the package's billable weight. Rates approximate 2025–26
//   commercial pricing; a production build would call a rate API (EasyPost, Shippo, or the carriers directly).
// - Sales tax uses each state's combined state + average local rate, collected by the marketplace on the
//   item price (marketplace-facilitator rules). A production build would use a tax service such as Avalara
//   or Stripe Tax for exact, address-level rates.

struct PostalAddress: Equatable {
    var name: String
    var street: String
    var city: String
    var state: String
    var zip: String

    var formatted: String { "\(name)\n\(street)\n\(city), \(state) \(zip)" }
    var cityLine: String { "\(city), \(state) \(zip)" }

    /// ASCII digits only: `isNumber` would also accept characters like "½" or Arabic-Indic digits.
    var zipIsValid: Bool { zip.count == 5 && zip.allSatisfy { $0.isASCII && $0.isNumber } }
    var stateIsValid: Bool { USState.byCode[state] != nil }
    /// The ZIP must belong to the chosen state. Otherwise a buyer could pick a no-tax state
    /// (or a ZIP next to the seller) and pay less tax or shipping than they owe.
    var zipMatchesState: Bool { USState.zipMatches(zip, state: state) }

    var problems: [String] {
        var issues: [String] = []
        if name.trimmingCharacters(in: .whitespaces).isEmpty { issues.append("Add a name") }
        if street.trimmingCharacters(in: .whitespaces).isEmpty { issues.append("Add a street address") }
        if city.trimmingCharacters(in: .whitespaces).isEmpty { issues.append("Add a city") }
        if !stateIsValid { issues.append("Choose a state") }
        if !zipIsValid { issues.append("ZIP code must be 5 digits") }
        else if stateIsValid, !zipMatchesState {
            issues.append("ZIP \(zip) isn't in \(USState.byCode[state]?.name ?? state)")
        }
        return issues
    }
    var isComplete: Bool { problems.isEmpty }
}

struct USState: Identifiable {
    let code: String
    let name: String
    /// Combined state + average local sales tax rate (Tax Foundation, 2025).
    let taxRate: Double
    let lat: Double
    let lon: Double
    var id: String { code }

    static let all: [USState] = [
        .init(code: "AL", name: "Alabama", taxRate: 0.0929, lat: 32.8, lon: -86.8),
        .init(code: "AK", name: "Alaska", taxRate: 0.0182, lat: 61.4, lon: -152.3),
        .init(code: "AZ", name: "Arizona", taxRate: 0.0852, lat: 34.3, lon: -111.7),
        .init(code: "AR", name: "Arkansas", taxRate: 0.0946, lat: 34.9, lon: -92.4),
        .init(code: "CA", name: "California", taxRate: 0.0885, lat: 37.2, lon: -119.5),
        .init(code: "CO", name: "Colorado", taxRate: 0.0789, lat: 39.0, lon: -105.5),
        .init(code: "CT", name: "Connecticut", taxRate: 0.0635, lat: 41.6, lon: -72.7),
        .init(code: "DE", name: "Delaware", taxRate: 0.0, lat: 39.0, lon: -75.5),
        .init(code: "DC", name: "District of Columbia", taxRate: 0.0600, lat: 38.9, lon: -77.0),
        .init(code: "FL", name: "Florida", taxRate: 0.0698, lat: 28.6, lon: -82.4),
        .init(code: "GA", name: "Georgia", taxRate: 0.0738, lat: 32.7, lon: -83.4),
        .init(code: "HI", name: "Hawaii", taxRate: 0.0450, lat: 20.8, lon: -156.3),
        .init(code: "ID", name: "Idaho", taxRate: 0.0603, lat: 44.4, lon: -114.6),
        .init(code: "IL", name: "Illinois", taxRate: 0.0889, lat: 40.0, lon: -89.2),
        .init(code: "IN", name: "Indiana", taxRate: 0.0700, lat: 39.9, lon: -86.3),
        .init(code: "IA", name: "Iowa", taxRate: 0.0694, lat: 42.1, lon: -93.5),
        .init(code: "KS", name: "Kansas", taxRate: 0.0865, lat: 38.5, lon: -98.4),
        .init(code: "KY", name: "Kentucky", taxRate: 0.0600, lat: 37.5, lon: -85.3),
        .init(code: "LA", name: "Louisiana", taxRate: 0.1011, lat: 31.1, lon: -92.0),
        .init(code: "ME", name: "Maine", taxRate: 0.0550, lat: 45.4, lon: -69.2),
        .init(code: "MD", name: "Maryland", taxRate: 0.0600, lat: 39.0, lon: -76.8),
        .init(code: "MA", name: "Massachusetts", taxRate: 0.0625, lat: 42.3, lon: -71.8),
        .init(code: "MI", name: "Michigan", taxRate: 0.0600, lat: 44.3, lon: -85.4),
        .init(code: "MN", name: "Minnesota", taxRate: 0.0814, lat: 46.3, lon: -94.3),
        .init(code: "MS", name: "Mississippi", taxRate: 0.0706, lat: 32.7, lon: -89.7),
        .init(code: "MO", name: "Missouri", taxRate: 0.0844, lat: 38.4, lon: -92.5),
        .init(code: "MT", name: "Montana", taxRate: 0.0, lat: 47.0, lon: -109.6),
        .init(code: "NE", name: "Nebraska", taxRate: 0.0697, lat: 41.5, lon: -99.8),
        .init(code: "NV", name: "Nevada", taxRate: 0.0824, lat: 39.3, lon: -116.6),
        .init(code: "NH", name: "New Hampshire", taxRate: 0.0, lat: 43.7, lon: -71.6),
        .init(code: "NJ", name: "New Jersey", taxRate: 0.0601, lat: 40.2, lon: -74.7),
        .init(code: "NM", name: "New Mexico", taxRate: 0.0763, lat: 34.4, lon: -106.1),
        .init(code: "NY", name: "New York", taxRate: 0.0853, lat: 42.9, lon: -75.5),
        .init(code: "NC", name: "North Carolina", taxRate: 0.0700, lat: 35.6, lon: -79.4),
        .init(code: "ND", name: "North Dakota", taxRate: 0.0709, lat: 47.5, lon: -100.5),
        .init(code: "OH", name: "Ohio", taxRate: 0.0724, lat: 40.3, lon: -82.8),
        .init(code: "OK", name: "Oklahoma", taxRate: 0.0906, lat: 35.6, lon: -97.5),
        .init(code: "OR", name: "Oregon", taxRate: 0.0, lat: 43.9, lon: -120.6),
        .init(code: "PA", name: "Pennsylvania", taxRate: 0.0634, lat: 40.9, lon: -77.8),
        .init(code: "RI", name: "Rhode Island", taxRate: 0.0700, lat: 41.7, lon: -71.5),
        .init(code: "SC", name: "South Carolina", taxRate: 0.0749, lat: 33.9, lon: -80.9),
        .init(code: "SD", name: "South Dakota", taxRate: 0.0611, lat: 44.4, lon: -100.2),
        .init(code: "TN", name: "Tennessee", taxRate: 0.0961, lat: 35.9, lon: -86.4),
        .init(code: "TX", name: "Texas", taxRate: 0.0820, lat: 31.5, lon: -99.3),
        .init(code: "UT", name: "Utah", taxRate: 0.0742, lat: 39.3, lon: -111.7),
        .init(code: "VT", name: "Vermont", taxRate: 0.0636, lat: 44.1, lon: -72.7),
        .init(code: "VA", name: "Virginia", taxRate: 0.0577, lat: 37.5, lon: -78.9),
        .init(code: "WA", name: "Washington", taxRate: 0.0947, lat: 47.4, lon: -120.5),
        .init(code: "WV", name: "West Virginia", taxRate: 0.0659, lat: 38.6, lon: -80.6),
        .init(code: "WI", name: "Wisconsin", taxRate: 0.0572, lat: 44.6, lon: -89.9),
        .init(code: "WY", name: "Wyoming", taxRate: 0.0544, lat: 43.0, lon: -107.6),
    ]

    static let byCode: [String: USState] = Dictionary(uniqueKeysWithValues: all.map { ($0.code, $0) })

    /// USPS ZIP prefixes (first three digits) for each state.
    static let zipPrefixes: [String: [ClosedRange<Int>]] = [
        "MA": [10...27, 55...55], "RI": [28...29], "NH": [30...38], "ME": [39...49],
        "VT": [50...54, 56...59], "CT": [60...69], "NJ": [70...89], "NY": [5...5, 100...149],
        "PA": [150...196], "DE": [197...199], "DC": [200...200, 202...205, 569...569],
        "VA": [201...201, 220...246], "MD": [206...219], "WV": [247...268], "NC": [270...289],
        "SC": [290...299], "GA": [300...319, 398...399], "FL": [320...349], "AL": [350...369],
        "TN": [370...385], "MS": [386...397], "KY": [400...427], "OH": [430...459],
        "IN": [460...479], "MI": [480...499], "IA": [500...528], "WI": [530...549],
        "MN": [550...567], "SD": [570...577], "ND": [580...588], "MT": [590...599],
        "IL": [600...629], "MO": [630...658], "KS": [660...679], "NE": [680...693],
        "LA": [700...714], "AR": [716...729], "OK": [730...749], "TX": [750...799, 885...885],
        "CO": [800...816], "WY": [820...831], "ID": [832...838], "UT": [840...847],
        "AZ": [850...865], "NM": [870...884], "NV": [889...898], "CA": [900...961],
        "HI": [967...968], "OR": [970...979], "WA": [980...994], "AK": [995...999],
    ]

    static func zipMatches(_ zip: String, state: String) -> Bool {
        guard let prefix = Int(zip.prefix(3)), let ranges = zipPrefixes[state] else { return false }
        return ranges.contains { $0.contains(prefix) }
    }
}

enum SalesTax {
    static func rate(for state: String) -> Double { USState.byCode[state]?.taxRate ?? 0 }

    static func amount(on subtotal: Double, state: String) -> Double {
        (subtotal * rate(for: state) * 100).rounded() / 100
    }

    static func label(for state: String) -> String {
        let r = rate(for: state)
        guard r > 0 else { return "No sales tax" }
        return "\(state) \((r * 100).formatted(.number.precision(.fractionLength(0...2))))%"
    }
}

enum DeliverySpeed: String, CaseIterable, Identifiable {
    case standard = "Standard"
    case express = "Express"
    var id: Self { self }
}

enum ShippingService: String, CaseIterable, Identifiable {
    case uspsGround = "USPS Ground Advantage"
    case upsGround = "UPS Ground"
    case fedexHome = "FedEx Home Delivery"
    case uspsPriority = "USPS Priority Mail"
    var id: Self { self }

    var carrier: Carrier {
        switch self {
        case .uspsGround, .uspsPriority: .usps
        case .upsGround: .ups
        case .fedexHome: .fedex
        }
    }

    var speed: DeliverySpeed { self == .uspsPriority ? .express : .standard }

    /// First pound by zone 1–8, then each additional pound by zone.
    private var table: (base: [Double], perLb: [Double]) {
        switch self {
        case .uspsGround: ([5.10, 5.20, 5.30, 5.45, 5.65, 5.85, 6.05, 6.45], [0.55, 0.65, 0.85, 1.15, 1.55, 1.95, 2.40, 2.90])
        case .upsGround: ([9.25, 9.50, 9.95, 10.40, 10.90, 11.30, 11.75, 12.30], [0.45, 0.55, 0.75, 0.95, 1.20, 1.45, 1.70, 2.00])
        case .fedexHome: ([9.40, 9.70, 10.10, 10.55, 11.05, 11.45, 11.90, 12.45], [0.47, 0.57, 0.77, 0.98, 1.23, 1.48, 1.74, 2.05])
        case .uspsPriority: ([8.70, 8.95, 9.30, 9.80, 10.50, 11.25, 12.10, 13.40], [0.90, 1.05, 1.35, 1.80, 2.40, 3.00, 3.60, 4.30])
        }
    }

    func cost(zone: Int, billablePounds: Int) -> Double {
        let i = min(max(zone, 1), 8) - 1
        let raw = table.base[i] + table.perLb[i] * Double(max(billablePounds - 1, 0))
        return (raw * 100).rounded() / 100
    }

    func transitDays(zone: Int) -> ClosedRange<Int> {
        switch (self, zone) {
        case (.uspsPriority, ...4): 1...2
        case (.uspsPriority, _): 2...3
        case (.uspsGround, ...2): 2...3
        case (.uspsGround, ...4): 2...4
        case (.uspsGround, ...6): 3...5
        case (.uspsGround, _): 4...5
        case (_, ...2): 1...2
        case (_, 3): 2...2
        case (_, 4): 2...3
        case (_, 5): 3...4
        default: 4...5
        }
    }

    /// USPS Ground Advantage stops at 70 lb; the others go to 150 lb.
    var maxPounds: Int { self == .uspsGround || self == .uspsPriority ? 70 : 150 }
}

struct ShippingQuote: Equatable {
    var service: ShippingService
    var zone: Int
    var billablePounds: Int
    var cost: Double
    var arrivesEarliest: Date
    var arrivesLatest: Date

    var arrivalText: String {
        let f = Date.FormatStyle().weekday(.abbreviated).month(.abbreviated).day()
        let a = arrivesEarliest.formatted(f), b = arrivesLatest.formatted(f)
        return a == b ? "Arrives \(a)" : "Arrives \(a) – \(b)"
    }
}

enum ShippingCalculator {
    /// Distance zone 1–8 between two addresses, from the state centers and ZIP prefixes.
    static func zone(fromState: String, fromZIP: String, toState: String, toZIP: String) -> Int {
        if fromZIP.prefix(3) == toZIP.prefix(3) { return 1 }
        if ["AK", "HI"].contains(fromState) != ["AK", "HI"].contains(toState) { return 8 }
        if fromState == toState { return 2 }
        guard let a = USState.byCode[fromState], let b = USState.byCode[toState] else { return 5 }
        let miles = distanceMiles(a.lat, a.lon, b.lat, b.lon)
        switch miles {
        case ..<50: return 1
        case ..<150: return 2
        case ..<300: return 3
        case ..<600: return 4
        case ..<1000: return 5
        case ..<1400: return 6
        case ..<1800: return 7
        default: return 8
        }
    }

    /// Cheapest service at the chosen speed. Packaging adds a quarter pound; carriers bill whole pounds.
    static func quote(weight: Double, fromState: String, fromZIP: String, to address: PostalAddress,
                      speed: DeliverySpeed, handlingDays: Int, now: Date = Date()) -> ShippingQuote {
        let z = zone(fromState: fromState, fromZIP: fromZIP, toState: address.state, toZIP: address.zip)
        let pounds = Int((weight + 0.25).rounded(.up))
        var options = ShippingService.allCases.filter { $0.speed == speed && pounds <= $0.maxPounds }
        if options.isEmpty { options = [.upsGround] }
        let best = options.min { $0.cost(zone: z, billablePounds: pounds) < $1.cost(zone: z, billablePounds: pounds) }!
        let transit = best.transitDays(zone: z)
        let shipDate = addBusinessDays(handlingDays, to: now)
        return ShippingQuote(service: best, zone: z, billablePounds: pounds,
                             cost: best.cost(zone: z, billablePounds: pounds),
                             arrivesEarliest: addBusinessDays(transit.lowerBound, to: shipDate),
                             arrivesLatest: addBusinessDays(transit.upperBound, to: shipDate))
    }

    private static func distanceMiles(_ lat1: Double, _ lon1: Double, _ lat2: Double, _ lon2: Double) -> Double {
        let r = 3958.8, rad = Double.pi / 180
        let dLat = (lat2 - lat1) * rad, dLon = (lon2 - lon1) * rad
        let h = sin(dLat / 2) * sin(dLat / 2) + cos(lat1 * rad) * cos(lat2 * rad) * sin(dLon / 2) * sin(dLon / 2)
        return 2 * r * asin(min(1, sqrt(h)))
    }

    private static func addBusinessDays(_ days: Int, to date: Date) -> Date {
        var d = date, left = days
        let cal = Calendar.current
        while left > 0 {
            d = cal.date(byAdding: .day, value: 1, to: d)!
            if !cal.isDateInWeekend(d) { left -= 1 }
        }
        return d
    }
}

/// One package in the cart: everything from one seller, quoted to the buyer's address.
struct Shipment: Identifiable {
    let seller: Seller
    let items: [(line: CartLine, listing: Listing)]
    let quote: ShippingQuote
    let tax: Double
    var id: UUID { seller.id }

    var subtotal: Double { items.reduce(0) { $0 + $1.listing.price * Double($1.line.quantity) } }
    var weight: Double { items.reduce(0) { $0 + $1.listing.weightLb * Double($1.line.quantity) } }
}
