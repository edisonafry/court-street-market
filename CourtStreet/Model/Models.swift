import SwiftUI
import UIKit

enum Role: String, CaseIterable, Identifiable {
    case buyer, seller, admin
    var id: Self { self }
    var title: String {
        switch self {
        case .buyer: "Buyer"
        case .seller: "Seller"
        case .admin: "Admin"
        }
    }
    var symbol: String {
        switch self {
        case .buyer: "bag.fill"
        case .seller: "storefront.fill"
        case .admin: "checkmark.shield.fill"
        }
    }
}

enum SellerKind: String, CaseIterable, Identifiable {
    case individual, business
    var id: Self { self }
    var title: String {
        switch self {
        case .individual: "Individual seller"
        case .business: "Small business"
        }
    }

    var symbol: String {
        switch self {
        case .individual: "person.fill"
        case .business: "storefront.fill"
        }
    }

    var summary: String {
        switch self {
        case .individual: "For people selling things they own, like textbooks, furniture, or a move-out sale."
        case .business: "For shops that sell many items or restock, like makers, boutiques, and used-book stores."
        }
    }

    /// Small businesses take returns for any reason within 14 days. Individual sellers only refund
    /// items that arrive damaged, wrong, or not as described (purchase protection covers those for everyone).
    var acceptsAnyReturn: Bool { self == .business }

    var returnPolicy: String {
        switch self {
        case .individual: "Returns only if an item arrives damaged, wrong, or not as described"
        case .business: "14-day returns on any item"
        }
    }

    struct Feature: Identifiable {
        let title: String
        let detail: String
        let included: Bool
        var id: String { title }
    }

    /// Same rows in the same order for both kinds, so the comparison lines up.
    var features: [Feature] {
        switch self {
        case .individual: [
            Feature(title: "Sign-up", detail: "Name, email, and payout details. Approved automatically.", included: true),
            Feature(title: "Listings", detail: "One of a kind (quantity 1). Photo, title, price, done.", included: true),
            Feature(title: "Inventory and SKUs", detail: "Not needed for one-off items.", included: false),
            Feature(title: "Branded storefront", detail: "Profile shows your initials.", included: false),
            Feature(title: "Verified business badge", detail: "Not available.", included: false),
            Feature(title: "Returns", detail: returnPolicy + ".", included: true),
            Feature(title: "Service fee", detail: "\(Int(MarketStore.serviceFeeRate * 100))% of each sale, taken from the payout. No monthly fee.", included: true),
        ]
        case .business: [
            Feature(title: "Sign-up", detail: "Business name plus identity and bank checks. Approved automatically when valid.", included: true),
            Feature(title: "Listings", detail: "Stock counts for items you restock.", included: true),
            Feature(title: "Inventory and SKUs", detail: "Track stock and SKUs on every listing, with low-stock alerts.", included: true),
            Feature(title: "Branded storefront", detail: "Upload your logo for your shop and listings.", included: true),
            Feature(title: "Verified business badge", detail: "Shown next to your name once checks pass.", included: true),
            Feature(title: "Returns", detail: returnPolicy + ", plus purchase protection.", included: true),
            Feature(title: "Service fee", detail: "\(Int(MarketStore.serviceFeeRate * 100))% of each sale, taken from the payout. No monthly fee.", included: true),
        ]
        }
    }
}

enum ReturnReason: String, CaseIterable, Identifiable {
    case notAsDescribed = "Not as described"
    case damaged = "Arrived damaged"
    case wrongItem = "Wrong item sent"
    case changedMind = "Changed my mind"
    var id: Self { self }

    /// Covered by purchase protection for every seller: full refund, free return label, and the seller can't decline.
    var isProtected: Bool { self != .changedMind }
}

enum ReturnStatus: Equatable {
    case requested
    case refunded(amount: Double, on: Date)
    case declined(reason: String)
}

struct ReturnRequest: Equatable {
    var reason: ReturnReason
    var note: String
    var requestedAt: Date
    var status: ReturnStatus = .requested

    var isPending: Bool { status == .requested }
}

enum Category: String, CaseIterable, Identifiable {
    case apparel, books, electronics, home, bags, outdoor, art, furniture
    var id: Self { self }

    var title: String {
        switch self {
        case .apparel: "Apparel"
        case .books: "Books"
        case .electronics: "Electronics"
        case .home: "Home"
        case .bags: "Bags"
        case .outdoor: "Outdoor"
        case .art: "Art & Handmade"
        case .furniture: "Furniture"
        }
    }

    var symbol: String {
        switch self {
        case .apparel: "tshirt.fill"
        case .books: "books.vertical.fill"
        case .electronics: "headphones"
        case .home: "lamp.table.fill"
        case .bags: "backpack.fill"
        case .outdoor: "bicycle"
        case .art: "paintpalette.fill"
        case .furniture: "sofa.fill"
        }
    }

    var gradient: [Color] {
        switch self {
        case .apparel: [Color(hex: 0x2E8B74), Color(hex: 0x0E4F40)]
        case .books: [Color(hex: 0xC98B4B), Color(hex: 0x7A4A22)]
        case .electronics: [Color(hex: 0x51627E), Color(hex: 0x232C3D)]
        case .home: [Color(hex: 0xD47A5A), Color(hex: 0x8C3F2B)]
        case .bags: [Color(hex: 0xC7B08A), Color(hex: 0x7D6A49)]
        case .outdoor: [Color(hex: 0x6E8B3D), Color(hex: 0x34491A)]
        case .art: [Color(hex: 0x9A6A9E), Color(hex: 0x52305A)]
        case .furniture: [Color(hex: 0x8E6E53), Color(hex: 0x4B3526)]
        }
    }

    /// Typical packed weight in pounds, used when a seller doesn't enter one.
    var typicalWeight: Double {
        switch self {
        case .apparel: 1.2
        case .books: 1.8
        case .electronics: 2.0
        case .home: 3.5
        case .bags: 1.8
        case .outdoor: 3.0
        case .art: 2.5
        case .furniture: 35
        }
    }
}

enum Condition: String, CaseIterable, Identifiable {
    case new = "New"
    case likeNew = "Like new"
    case used = "Used"
    var id: Self { self }

    var priceFactor: Double {
        switch self {
        case .new: 1.0
        case .likeNew: 0.85
        case .used: 0.68
        }
    }
}

enum ListingStatus: Equatable {
    case active
    case pendingReview(reason: String)
    case rejected(reason: String)
    case inactive

    var title: String {
        switch self {
        case .active: "Active"
        case .pendingReview: "In review"
        case .rejected: "Needs changes"
        case .inactive: "Inactive"
        }
    }

    var color: Color {
        switch self {
        case .active: .brand
        case .pendingReview: .orange
        case .rejected: .red
        case .inactive: .gray
        }
    }

    var reason: String? {
        switch self {
        case .pendingReview(let r), .rejected(let r): r
        default: nil
        }
    }

    var isPending: Bool { if case .pendingReview = self { true } else { false } }
    var isRejected: Bool { if case .rejected = self { true } else { false } }
}

/// A listing photo: a sample photo bundled in Assets.xcassets/ListingPhotos, or one the seller added.
enum ListingPhoto: Equatable, Hashable {
    case asset(String)
    case data(Data)

    var image: UIImage? {
        switch self {
        case .asset(let name): UIImage(named: name)
        case .data(let data): UIImage(data: data)
        }
    }

    /// Sellers can add up to this many photos to one listing.
    static let maxPerListing = 6
}

struct Listing: Identifiable, Equatable {
    let id: UUID
    var title: String
    var price: Double
    var category: Category
    var condition: Condition
    var details: String
    var sellerID: UUID
    var stock: Int
    var sku: String?
    var symbol: String
    /// First photo is the cover. Empty means the listing shows category art.
    var photos: [ListingPhoto]
    var status: ListingStatus
    var createdAt: Date
    var rating: Double
    var reviewCount: Int
    var shipsInDays: Int
    /// Shipping weight in pounds, used for carrier rate quotes.
    var weightLb: Double
    var aiAssisted: Bool = false

    var isPurchasable: Bool { status == .active && stock > 0 }
}

struct Seller: Identifiable, Equatable {
    let id: UUID
    var name: String
    var kind: SellerKind
    var tagline: String
    /// "City, ST"
    var location: String
    var zip: String
    var rating: Double
    var reviewCount: Int
    var verified: Bool
    var joined: Date
    var logo: Data?
    var monogramColor: Color

    var initials: String {
        name.split(separator: " ").compactMap(\.first).filter(\.isLetter).prefix(2).map(String.init).joined()
    }

    var state: String { location.components(separatedBy: ", ").last ?? "" }
}

struct Review: Identifiable, Equatable {
    let id = UUID()
    var author: String
    var stars: Int
    var comment: String
    var date: Date
}

struct CartLine: Identifiable, Equatable {
    var id: UUID { listingID }
    let listingID: UUID
    var quantity: Int
}

enum PaymentMethod: String, CaseIterable, Identifiable {
    case card = "Credit card"
    case applePay = "Apple Pay"
    case paypal = "PayPal"
    var id: Self { self }

    var symbol: String {
        switch self {
        case .card: "creditcard.fill"
        case .applePay: "apple.logo"
        case .paypal: "p.circle.fill"
        }
    }

    var detail: String {
        switch self {
        case .card: "Visa ending 4242"
        case .applePay: "Pay with Face ID"
        case .paypal: "victor.a@example.com"
        }
    }
}

enum Carrier: String, CaseIterable, Identifiable {
    case usps = "USPS"
    case ups = "UPS"
    case fedex = "FedEx"
    var id: Self { self }

    var labelRate: Double {
        switch self {
        case .usps: 5.40
        case .ups: 8.95
        case .fedex: 9.60
        }
    }

    func trackingURL(_ number: String) -> URL? {
        let n = number.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? number
        switch self {
        case .usps: return URL(string: "https://tools.usps.com/go/TrackConfirmAction?tLabels=\(n)")
        case .ups: return URL(string: "https://www.ups.com/track?tracknum=\(n)")
        case .fedex: return URL(string: "https://www.fedex.com/fedextrack/?trknbr=\(n)")
        }
    }

    func makeTrackingNumber() -> String {
        let digits = (0..<16).map { _ in String(Int.random(in: 0...9)) }.joined()
        switch self {
        case .usps: return "9400" + digits.prefix(18)
        case .ups: return "1Z" + String(digits.prefix(16))
        case .fedex: return String(digits.prefix(12))
        }
    }
}

enum OrderStatus: Int, CaseIterable, Comparable, Identifiable {
    case placed, shipped, outForDelivery, delivered
    var id: Self { self }

    static func < (lhs: OrderStatus, rhs: OrderStatus) -> Bool { lhs.rawValue < rhs.rawValue }

    var title: String {
        switch self {
        case .placed: "Order placed"
        case .shipped: "Shipped"
        case .outForDelivery: "Out for delivery"
        case .delivered: "Delivered"
        }
    }

    var shortTitle: String {
        switch self {
        case .placed: "Processing"
        case .shipped: "In transit"
        case .outForDelivery: "Out for delivery"
        case .delivered: "Delivered"
        }
    }

    var symbol: String {
        switch self {
        case .placed: "checkmark.circle.fill"
        case .shipped: "shippingbox.fill"
        case .outForDelivery: "truck.box.fill"
        case .delivered: "house.fill"
        }
    }

    var color: Color {
        switch self {
        case .placed: .orange
        case .shipped, .outForDelivery: .blue
        case .delivered: .brand
        }
    }

    var next: OrderStatus? { OrderStatus(rawValue: rawValue + 1) }
}

struct OrderLine: Identifiable, Equatable {
    let id = UUID()
    let listingID: UUID
    var title: String
    var price: Double
    var quantity: Int
    var symbol: String
    var category: Category
    var photo: ListingPhoto?

    var total: Double { price * Double(quantity) }
}

struct Order: Identifiable, Equatable {
    let id: UUID
    var number: String
    var buyerName: String
    var sellerID: UUID
    var lines: [OrderLine]
    var shipping: Double
    var payment: PaymentMethod
    var address: String
    /// The address on one line without the buyer's name, for screens that already show the name.
    var shipToLine: String {
        var parts = address.split(separator: "\n").map(String.init)
        if parts.first == buyerName { parts.removeFirst() }
        return parts.joined(separator: ", ")
    }
    var placedAt: Date
    var status: OrderStatus
    var carrier: Carrier?
    var trackingNumber: String?
    var labelPurchased = false
    var review: Review?
    /// Sales tax collected by the marketplace and passed to the state; not part of the seller's payout.
    var tax: Double = 0
    var shippingService: ShippingService?
    var shippingZone: Int?
    var billablePounds: Int?

    /// What a label from this carrier costs for this package; matches what the buyer paid for the quoted carrier.
    func labelPrice(_ carrier: Carrier) -> Double {
        guard let zone = shippingZone, let pounds = billablePounds else { return carrier.labelRate }
        if let service = shippingService, service.carrier == carrier { return shipping }
        let service: ShippingService = switch carrier {
        case .usps: .uspsGround
        case .ups: .upsGround
        case .fedex: .fedexHome
        }
        return service.cost(zone: zone, billablePounds: pounds)
    }

    var subtotal: Double { lines.reduce(0) { $0 + $1.total } }
    var total: Double { subtotal + shipping + tax }
    var serviceFee: Double { (subtotal * MarketStore.serviceFeeRate * 100).rounded() / 100 }
    var payout: Double { subtotal - serviceFee }
    var itemCount: Int { lines.reduce(0) { $0 + $1.quantity } }

    // MARK: Returns and refunds

    var returnRequest: ReturnRequest?

    /// Returns can be requested for 14 days after delivery. Orders don't store a delivery date,
    /// so the window is counted as 21 days from the order (about a week in transit plus 14 days).
    var returnDeadline: Date { placedAt.addingTimeInterval(21 * 86_400) }

    var isDeclined: Bool { if case .declined = returnRequest?.status { true } else { false } }

    /// A declined change of mind can be followed by one protected return (see `requestReturn`), before the deadline.
    var canRequestReturn: Bool {
        status == .delivered && Date() <= returnDeadline && (returnRequest == nil || isDeclined)
    }

    /// Protected reasons refund everything the buyer paid. A change of mind refunds the items
    /// and their tax; the original shipping isn't refunded and the buyer pays to send it back.
    func refundAmount(for reason: ReturnReason) -> Double {
        reason.isProtected ? total : subtotal + tax
    }

    var refundedAmount: Double? {
        if case .refunded(let amount, _) = returnRequest?.status { return amount }
        return nil
    }

    var isRefunded: Bool { refundedAmount != nil }

    /// A refund reverses the seller's payout, and Court Street returns its service fee.
    var netPayout: Double { isRefunded ? 0 : payout }

    /// Status shown on order rows: a return in progress or a refund takes priority over shipping status.
    var pillText: String {
        switch returnRequest?.status {
        case .requested: "Return requested"
        case .refunded: "Refunded"
        case .declined, nil: status.shortTitle
        }
    }

    var pillColor: Color {
        switch returnRequest?.status {
        case .requested: .orange
        case .refunded: .secondary
        case .declined, nil: status.color
        }
    }
}

enum ApplicationStatus: Equatable {
    case pending, approved, rejected(String)
}

struct SellerApplication: Identifiable, Equatable {
    let id = UUID()
    var businessName: String
    var category: String
    var location: String
    var submitted: Date
    var identityVerified: Bool
    var bankVerified: Bool
    var note: String
    var status: ApplicationStatus = .pending
}

enum AccountStatus: String, Equatable {
    case active = "Active"
    case suspended = "Suspended"
    case deactivated = "Deactivated"

    var color: Color {
        switch self {
        case .active: .brand
        case .suspended: .orange
        case .deactivated: .gray
        }
    }
}

struct UserAccount: Identifiable, Equatable {
    let id = UUID()
    var name: String
    var email: String
    var type: String
    var joined: Date
    var orders: Int
    var reports: Int
    var status: AccountStatus = .active
}

// MARK: - Navigation routes

struct ListingRoute: Hashable { let id: UUID }
struct SellerRoute: Hashable { let id: UUID }
struct OrderRoute: Hashable { let id: UUID }
struct CollectionRoute: Hashable { let id: String }
struct CheckoutRoute: Hashable {}
