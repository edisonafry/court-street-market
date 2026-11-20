import SwiftUI
import Observation

enum BuyerTab: String, Hashable { case home, search, cart, orders, account }
enum SellerTab: String, Hashable { case overview, listings, sell, orders, account }
enum AdminTab: String, Hashable { case overview, approvals, accounts, account }

struct Toast: Equatable, Identifiable {
    let id = UUID()
    var message: String
    var symbol: String = "checkmark.circle.fill"
}

@Observable
final class MarketStore {
    static let serviceFeeRate = 0.08

    // Session
    var isSignedIn = false
    var role: Role = .buyer
    var buyerName = "Victor Alvarez"
    var buyerEmail = "victor.a@example.com"
    var deliveryArea = "Athens, Ohio 45701"
    var shippingAddress = "Victor Alvarez\n12 Court St, Apt 3\nAthens, OH 45701"

    // Navigation
    var buyerTab: BuyerTab = .home
    var sellerTab: SellerTab = .overview
    var adminTab: AdminTab = .overview
    var toast: Toast?

    // Data
    var sellers: [Seller]
    var listings: [Listing]
    var reviews: [UUID: [Review]]
    var orders: [Order]
    var cart: [CartLine] = []
    var saved: Set<UUID> = []
    var applications: [SellerApplication]
    var accounts: [UserAccount]
    let currentSellerID: UUID
    var autoApprovedToday = (listings: 18, sellers: 3)
    private var nextOrderNumber = 1047

    init() {
        let data = SampleData.make()
        sellers = data.sellers
        listings = data.listings
        reviews = data.reviews
        orders = data.orders
        applications = data.applications
        accounts = data.accounts
        currentSellerID = data.currentSellerID
        #if DEBUG
        applyDemoLaunchArguments()
        #endif
    }

    #if DEBUG
    /// e.g. `-demoRole seller -demoTab listings -demoCart 1` jumps straight to a screen.
    private func applyDemoLaunchArguments() {
        let defaults = UserDefaults.standard
        guard let raw = defaults.string(forKey: "demoRole"), let role = Role(rawValue: raw) else { return }
        self.role = role
        isSignedIn = true
        let tab = defaults.string(forKey: "demoTab") ?? ""
        buyerTab = BuyerTab(rawValue: tab) ?? .home
        sellerTab = SellerTab(rawValue: tab) ?? .overview
        adminTab = AdminTab(rawValue: tab) ?? .overview
        if defaults.bool(forKey: "demoCart") {
            activeListings.filter { $0.stock > 0 }.prefix(2).forEach { addToCart($0) }
        }
        if let appearance = defaults.string(forKey: "demoAppearance") {
            defaults.set(appearance, forKey: "appearance")
        }
    }
    #endif

    var firstName: String { buyerName.split(separator: " ").first.map(String.init) ?? buyerName }

    func showToast(_ message: String, symbol: String = "checkmark.circle.fill") {
        toast = Toast(message: message, symbol: symbol)
    }

    func signIn(as role: Role) {
        self.role = role
        isSignedIn = true
    }

    func signOut() {
        isSignedIn = false
        buyerTab = .home
        sellerTab = .overview
        adminTab = .overview
    }

    // MARK: Lookup

    func listing(_ id: UUID) -> Listing? { listings.first { $0.id == id } }
    func seller(_ id: UUID) -> Seller? { sellers.first { $0.id == id } }
    func order(_ id: UUID) -> Order? { orders.first { $0.id == id } }

    var activeListings: [Listing] {
        listings.filter { $0.status == .active }.sorted { $0.createdAt > $1.createdAt }
    }

    func listings(for sellerID: UUID) -> [Listing] {
        listings.filter { $0.sellerID == sellerID && $0.status == .active }
    }

    // MARK: Buyer – cart

    var cartCount: Int { cart.reduce(0) { $0 + $1.quantity } }

    var cartItems: [(line: CartLine, listing: Listing)] {
        cart.compactMap { line in listing(line.listingID).map { (line, $0) } }
    }

    var cartSubtotal: Double { cartItems.reduce(0) { $0 + $1.listing.price * Double($1.line.quantity) } }

    /// One shipping charge per seller, since each seller ships separately.
    var cartShipping: Double {
        Dictionary(grouping: cartItems, by: { $0.listing.sellerID })
            .values
            .reduce(0) { $0 + ($1.map(\.listing.shippingCost).max() ?? 0) }
    }

    var cartTotal: Double { cartSubtotal + cartShipping }

    func addToCart(_ listing: Listing, quantity: Int = 1) {
        if let i = cart.firstIndex(where: { $0.listingID == listing.id }) {
            cart[i].quantity = min(listing.stock, cart[i].quantity + quantity)
        } else {
            cart.append(CartLine(listingID: listing.id, quantity: min(listing.stock, quantity)))
        }
    }

    func setQuantity(_ quantity: Int, for listingID: UUID) {
        guard let i = cart.firstIndex(where: { $0.listingID == listingID }) else { return }
        if quantity <= 0 { cart.remove(at: i) } else { cart[i].quantity = quantity }
    }

    func removeFromCart(_ listingID: UUID) {
        cart.removeAll { $0.listingID == listingID }
    }

    func toggleSaved(_ id: UUID) {
        if saved.contains(id) { saved.remove(id) } else { saved.insert(id) }
    }

    /// Splits the unified checkout into one order per seller and decrements inventory.
    func placeOrder(payment: PaymentMethod) -> [Order] {
        let grouped = Dictionary(grouping: cartItems, by: { $0.listing.sellerID })
        var placed: [Order] = []
        for (sellerID, items) in grouped.sorted(by: { $0.key.uuidString < $1.key.uuidString }) {
            let lines = items.map {
                OrderLine(listingID: $0.listing.id, title: $0.listing.title, price: $0.listing.price,
                          quantity: $0.line.quantity, symbol: $0.listing.symbol,
                          category: $0.listing.category, photo: $0.listing.photo)
            }
            let order = Order(
                id: UUID(), number: "CS-\(nextOrderNumber)", buyerName: buyerName, sellerID: sellerID,
                lines: lines, shipping: items.map(\.listing.shippingCost).max() ?? 0, payment: payment,
                address: shippingAddress, placedAt: Date(), status: .placed
            )
            nextOrderNumber += 1
            placed.append(order)
            for item in items {
                if let i = listings.firstIndex(where: { $0.id == item.listing.id }) {
                    listings[i].stock = max(0, listings[i].stock - item.line.quantity)
                }
            }
        }
        orders.insert(contentsOf: placed, at: 0)
        cart.removeAll()
        return placed
    }

    var buyerOrders: [Order] {
        orders.filter { $0.buyerName == buyerName }.sorted { $0.placedAt > $1.placedAt }
    }

    func advance(_ orderID: UUID) {
        guard let i = orders.firstIndex(where: { $0.id == orderID }), let next = orders[i].status.next else { return }
        if next == .shipped, orders[i].carrier == nil {
            orders[i].carrier = .usps
            orders[i].trackingNumber = Carrier.usps.makeTrackingNumber()
        }
        orders[i].status = next
    }

    func submitReview(orderID: UUID, stars: Int, comment: String) {
        guard let i = orders.firstIndex(where: { $0.id == orderID }) else { return }
        let review = Review(author: firstName, stars: stars, comment: comment, date: Date())
        orders[i].review = review
        let sellerID = orders[i].sellerID
        reviews[sellerID, default: []].insert(review, at: 0)
        if let s = sellers.firstIndex(where: { $0.id == sellerID }) {
            let total = sellers[s].rating * Double(sellers[s].reviewCount) + Double(stars)
            sellers[s].reviewCount += 1
            sellers[s].rating = total / Double(sellers[s].reviewCount)
        }
    }

    // MARK: Seller

    var currentSeller: Seller { seller(currentSellerID)! }

    var currentSellerKind: SellerKind {
        get { currentSeller.kind }
        set {
            if let i = sellers.firstIndex(where: { $0.id == currentSellerID }) { sellers[i].kind = newValue }
        }
    }

    func setStorefrontLogo(_ data: Data?) {
        if let i = sellers.firstIndex(where: { $0.id == currentSellerID }) { sellers[i].logo = data }
    }

    var myListings: [Listing] {
        listings.filter { $0.sellerID == currentSellerID }.sorted { $0.createdAt > $1.createdAt }
    }

    var mySales: [Order] {
        orders.filter { $0.sellerID == currentSellerID }.sorted { $0.placedAt > $1.placedAt }
    }

    var ordersToShip: [Order] { mySales.filter { $0.status == .placed } }
    var lowStock: [Listing] { myListings.filter { $0.status == .active && $0.stock <= 2 } }

    /// Sample history plus orders placed this session.
    var sellerMonth: (gross: Double, orders: Int, payout: Double) {
        let live = mySales.filter { Calendar.current.isDate($0.placedAt, equalTo: Date(), toGranularity: .month) }
        let gross = 1_056.0 + live.reduce(0) { $0 + $1.subtotal }
        let payout = 98.40 + live.filter { $0.status == .delivered }.reduce(0) { $0 + $1.payout }
        return (gross, 22 + live.count, payout)
    }

    func submit(_ draft: ListingDraft) -> SubmissionResult {
        let issues = ListingValidator.issues(for: draft)
        guard issues.isEmpty, let price = draft.price, let category = draft.category else { return .blocked(issues) }

        let flagged = ListingValidator.flaggedTerm(in: draft)
        let status: ListingStatus = flagged.map { .pendingReview(reason: "Possible prohibited item: “\($0)”") } ?? .active
        let listing = Listing(
            id: draft.editingID ?? UUID(),
            title: draft.title.trimmingCharacters(in: .whitespacesAndNewlines),
            price: price, category: category, condition: draft.condition,
            details: draft.details.trimmingCharacters(in: .whitespacesAndNewlines),
            sellerID: currentSellerID,
            stock: currentSellerKind == .business ? max(1, draft.stock) : 1,
            sku: draft.sku.isEmpty ? nil : draft.sku,
            symbol: draft.symbol ?? category.symbol,
            photo: draft.photo, status: status, createdAt: Date(),
            rating: 0, reviewCount: 0, shipsInDays: 2, shippingCost: 4.99,
            aiAssisted: draft.aiAssisted
        )
        if let i = listings.firstIndex(where: { $0.id == listing.id }) {
            listings[i] = listing
        } else {
            listings.insert(listing, at: 0)
        }
        if flagged == nil { autoApprovedToday.listings += 1 }
        return flagged == nil ? .published(listing) : .needsReview(listing, status.reason ?? "")
    }

    func setActive(_ active: Bool, listingID: UUID) {
        guard let i = listings.firstIndex(where: { $0.id == listingID }) else { return }
        listings[i].status = active ? .active : .inactive
    }

    func updateListing(_ listing: Listing) {
        guard let i = listings.firstIndex(where: { $0.id == listing.id }) else { return }
        listings[i] = listing
    }

    func deleteListing(_ id: UUID) {
        listings.removeAll { $0.id == id }
        cart.removeAll { $0.listingID == id }
    }

    func ship(_ orderID: UUID, carrier: Carrier, trackingNumber: String?, buyLabel: Bool) {
        guard let i = orders.firstIndex(where: { $0.id == orderID }) else { return }
        orders[i].carrier = carrier
        orders[i].trackingNumber = trackingNumber ?? carrier.makeTrackingNumber()
        orders[i].labelPurchased = buyLabel
        orders[i].status = .shipped
    }

    // MARK: Admin

    var pendingListings: [Listing] { listings.filter { $0.status.isPending } }
    var pendingApplications: [SellerApplication] { applications.filter { $0.status == .pending } }
    var approvalCount: Int { pendingListings.count + pendingApplications.count }

    func approveListing(_ id: UUID) {
        guard let i = listings.firstIndex(where: { $0.id == id }) else { return }
        listings[i].status = .active
    }

    func rejectListing(_ id: UUID, reason: String) {
        guard let i = listings.firstIndex(where: { $0.id == id }) else { return }
        listings[i].status = .rejected(reason: reason)
    }

    func decide(application id: UUID, approve: Bool, reason: String = "") {
        guard let i = applications.firstIndex(where: { $0.id == id }) else { return }
        applications[i].status = approve ? .approved : .rejected(reason)
    }

    func setStatus(_ status: AccountStatus, account id: UUID) {
        guard let i = accounts.firstIndex(where: { $0.id == id }) else { return }
        accounts[i].status = status
    }
}

// MARK: - Listing validation (automatic approval)

struct ListingDraft {
    var editingID: UUID?
    var title = ""
    var details = ""
    var price: Double?
    var category: Category?
    var condition: Condition = .new
    var stock = 1
    var sku = ""
    var photo: Data?
    var symbol: String?
    var aiAssisted = false

    init() {}

    init(listing: Listing) {
        editingID = listing.id
        title = listing.title
        details = listing.details
        price = listing.price
        category = listing.category
        condition = listing.condition
        stock = listing.stock
        sku = listing.sku ?? ""
        photo = listing.photo
        symbol = listing.symbol
        aiAssisted = listing.aiAssisted
    }
}

enum ValidationIssue: String, CaseIterable, Identifiable {
    case photo = "Add at least one photo"
    case title = "Add a product title"
    case category = "Choose a category"
    case description = "Add a description"
    case price = "Enter a price above $0"
    var id: Self { self }
}

enum SubmissionResult {
    case published(Listing)
    case needsReview(Listing, String)
    case blocked([ValidationIssue])
}

enum ListingValidator {
    /// Placeholder policy list; prohibited categories are an open stakeholder question.
    static let prohibitedTerms = ["alcohol", "beer", "vape", "firearm", "weapon", "replica", "counterfeit", "fake id", "prescription"]

    static func issues(for d: ListingDraft) -> [ValidationIssue] {
        var issues: [ValidationIssue] = []
        if d.photo == nil && d.symbol == nil { issues.append(.photo) }
        if d.title.trimmingCharacters(in: .whitespaces).isEmpty { issues.append(.title) }
        if d.category == nil { issues.append(.category) }
        if d.details.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { issues.append(.description) }
        if (d.price ?? 0) <= 0 { issues.append(.price) }
        return issues
    }

    static func flaggedTerm(in d: ListingDraft) -> String? {
        let text = (d.title + " " + d.details).lowercased()
        return prohibitedTerms.first { text.contains($0) }
    }
}
