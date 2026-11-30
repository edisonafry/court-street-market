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
    /// Longest review comment or return note a buyer can submit.
    static let maxNoteLength = 500

    // Session
    var isSignedIn = false
    var role: Role = .buyer
    var buyerName = "Victor Alvarez"
    var buyerEmail = "victor.a@example.com"
    var shippingAddress = SampleData.buyerAddress
    var deliverySpeed: DeliverySpeed = .standard
    var deliveryArea: String { shippingAddress.cityLine }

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
    /// IDs of the orders seeded at launch, so admin sales reports can count only orders placed this session.
    private let launchOrderIDs: Set<UUID>
    /// Orders that belong to the signed-in buyer: the demo buyer's sample history plus orders placed this session.
    /// Matching on the buyer's name instead would let someone register as "Alex Morgan" and read Alex's orders and address.
    private var myOrderIDs: Set<UUID>
    var cart: [CartLine] = []
    var saved: Set<UUID> = []
    /// Most recent first, no duplicates, capped at 8. In memory only, so it resets on launch.
    var recentlyViewed: [UUID] = []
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
        launchOrderIDs = Set(data.orders.map(\.id))
        myOrderIDs = Set(data.orders.filter { $0.buyerName == SampleData.buyerAddress.name }.map(\.id))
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

    /// Admin status of an account, looked up by email (case-insensitive). Unknown emails count as active.
    func accountStatus(email: String) -> AccountStatus {
        let key = email.trimmingCharacters(in: .whitespaces).lowercased()
        return accounts.first { $0.email.lowercased() == key }?.status ?? .active
    }

    func emailInUse(_ email: String) -> Bool {
        let key = email.trimmingCharacters(in: .whitespaces).lowercased()
        return accounts.contains { $0.email.lowercased() == key }
    }

    /// A suspended or deactivated buyer can browse but can't check out.
    var buyerCanPurchase: Bool { accountStatus(email: buyerEmail) == .active }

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

    /// Badge count. Uses cartItems so lines a seller deactivated or sold out don't count.
    var cartCount: Int { cartItems.reduce(0) { $0 + $1.line.quantity } }

    /// Cart lines that can still be bought, with quantities capped at current stock.
    /// A seller can lower stock or deactivate a listing after it's in someone's cart.
    var cartItems: [(line: CartLine, listing: Listing)] {
        cart.compactMap { line in
            guard let l = listing(line.listingID), l.isPurchasable else { return nil }
            return (CartLine(listingID: line.listingID, quantity: min(line.quantity, l.stock)), l)
        }
    }

    var cartSubtotal: Double { cartItems.reduce(0) { $0 + $1.listing.price * Double($1.line.quantity) } }

    /// Each seller ships separately, so each seller's items become one package with its own rate quote.
    var cartShipments: [Shipment] {
        Dictionary(grouping: cartItems, by: { $0.listing.sellerID })
            .compactMap { sellerID, items -> Shipment? in
                guard let seller = seller(sellerID) else { return nil }
                let weight = items.reduce(0) { $0 + $1.listing.weightLb * Double($1.line.quantity) }
                let quote = ShippingCalculator.quote(weight: weight, fromState: seller.state, fromZIP: seller.zip,
                                                     to: shippingAddress, speed: deliverySpeed,
                                                     handlingDays: items.map(\.listing.shipsInDays).max() ?? 2)
                let subtotal = items.reduce(0) { $0 + $1.listing.price * Double($1.line.quantity) }
                return Shipment(seller: seller, items: items, quote: quote,
                                tax: SalesTax.amount(on: subtotal, state: shippingAddress.state))
            }
            .sorted { $0.seller.name < $1.seller.name }
    }

    var cartShipping: Double { cartShipments.reduce(0) { $0 + $1.quote.cost } }
    var cartTax: Double { cartShipments.reduce(0) { $0 + $1.tax } }
    var cartTotal: Double { cartSubtotal + cartShipping + cartTax }

    /// Shipping estimate for one item to the buyer's current address (product page).
    func shippingQuote(for listing: Listing) -> ShippingQuote? {
        guard let seller = seller(listing.sellerID), shippingAddress.isComplete else { return nil }
        return ShippingCalculator.quote(weight: listing.weightLb, fromState: seller.state, fromZIP: seller.zip,
                                        to: shippingAddress, speed: .standard, handlingDays: listing.shipsInDays)
    }

    /// Returns false when stock capped the amount, so the caller can tell the buyer how many are left.
    @discardableResult
    func addToCart(_ listing: Listing, quantity: Int = 1) -> Bool {
        // Use the store's current copy: the caller's may be stale (stock or status changed since the page opened).
        guard quantity > 0, let listing = self.listing(listing.id), listing.isPurchasable else { return false }
        let current = cart.first { $0.listingID == listing.id }?.quantity ?? 0
        let newQuantity = min(listing.stock, current + quantity)
        if let i = cart.firstIndex(where: { $0.listingID == listing.id }) {
            cart[i].quantity = newQuantity
        } else {
            cart.append(CartLine(listingID: listing.id, quantity: newQuantity))
        }
        return newQuantity == current + quantity
    }

    func setQuantity(_ quantity: Int, for listingID: UUID) {
        guard let i = cart.firstIndex(where: { $0.listingID == listingID }) else { return }
        if quantity <= 0 { cart.remove(at: i) } else { cart[i].quantity = min(quantity, listing(listingID)?.stock ?? quantity) }
    }

    func removeFromCart(_ listingID: UUID) {
        cart.removeAll { $0.listingID == listingID }
    }

    func toggleSaved(_ id: UUID) {
        if saved.contains(id) { saved.remove(id) } else { saved.insert(id) }
    }

    func noteViewed(_ id: UUID) {
        recentlyViewed.removeAll { $0 == id }
        recentlyViewed.insert(id, at: 0)
        if recentlyViewed.count > 8 { recentlyViewed.removeLast(recentlyViewed.count - 8) }
    }

    /// Splits the unified checkout into one order per seller and decrements inventory.
    func placeOrder(payment: PaymentMethod) -> [Order] {
        // The checkout button checks these too; checking here as well means no other path can skip them.
        guard isSignedIn, role == .buyer, buyerCanPurchase, shippingAddress.isComplete else { return [] }
        var placed: [Order] = []
        for shipment in cartShipments {
            let items = shipment.items
            let lines = items.map {
                OrderLine(listingID: $0.listing.id, title: $0.listing.title, price: $0.listing.price,
                          quantity: $0.line.quantity, symbol: $0.listing.symbol,
                          category: $0.listing.category, photo: $0.listing.photos.first)
            }
            var order = Order(
                id: UUID(), number: "CS-\(nextOrderNumber)", buyerName: buyerName, sellerID: shipment.seller.id,
                lines: lines, shipping: shipment.quote.cost, payment: payment,
                address: shippingAddress.formatted, placedAt: Date(), status: .placed,
                carrier: shipment.quote.service.carrier
            )
            order.tax = shipment.tax
            order.shippingService = shipment.quote.service
            order.shippingZone = shipment.quote.zone
            order.billablePounds = shipment.quote.billablePounds
            nextOrderNumber += 1
            placed.append(order)
            for item in items {
                if let i = listings.firstIndex(where: { $0.id == item.listing.id }) {
                    listings[i].stock = max(0, listings[i].stock - item.line.quantity)
                }
            }
        }
        orders.insert(contentsOf: placed, at: 0)
        myOrderIDs.formUnion(placed.map(\.id))
        cart.removeAll()
        return placed
    }

    /// The sample order history belongs to the demo buyer even if a new buyer account is registered mid-demo.
    var buyerOrders: [Order] {
        orders.filter { myOrderIDs.contains($0.id) }
            .sorted { $0.placedAt > $1.placedAt }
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
        // Only a delivered order that has no review yet can be rated, so a double tap can't count twice.
        guard let i = orders.firstIndex(where: { $0.id == orderID }),
              orders[i].status == .delivered, orders[i].review == nil else { return }
        let stars = min(5, max(1, stars))
        let comment = String(comment.trimmingCharacters(in: .whitespacesAndNewlines).prefix(MarketStore.maxNoteLength))
        let review = Review(author: firstName, stars: stars, comment: comment, date: Date())
        orders[i].review = review
        let sellerID = orders[i].sellerID
        // One review per order, so each listing in the order gets one new review, even if it appears on two lines.
        var listingIDs: [UUID] = []
        for line in orders[i].lines where !listingIDs.contains(line.listingID) {
            listingIDs.append(line.listingID)
        }
        reviews[sellerID, default: []].insert(review, at: 0)
        if let s = sellers.firstIndex(where: { $0.id == sellerID }) {
            let total = sellers[s].rating * Double(sellers[s].reviewCount) + Double(stars)
            sellers[s].reviewCount += 1
            sellers[s].rating = total / Double(sellers[s].reviewCount)
        }
        for listingID in listingIDs {
            guard let l = listings.firstIndex(where: { $0.id == listingID }) else { continue }
            // Compute the new values first, then assign them (see the exclusivity note in refundReturn).
            let total = listings[l].rating * Double(listings[l].reviewCount) + Double(stars)
            let count = listings[l].reviewCount + 1
            listings[l].reviewCount = count
            listings[l].rating = total / Double(count)
        }
    }

    // MARK: Returns and refunds

    /// The buyer asks for a return on a delivered order. Individual sellers only take protected reasons.
    func requestReturn(orderID: UUID, reason: ReturnReason, note: String) {
        guard let i = orders.firstIndex(where: { $0.id == orderID }), orders[i].canRequestReturn else { return }
        if !reason.isProtected, seller(orders[i].sellerID)?.kind.acceptsAnyReturn != true { return }
        // After a decline, only a purchase protection reason can be requested again.
        if orders[i].isDeclined, !reason.isProtected { return }
        let note = String(note.trimmingCharacters(in: .whitespacesAndNewlines).prefix(MarketStore.maxNoteLength))
        orders[i].returnRequest = ReturnRequest(reason: reason, note: note,
                                                requestedAt: Date())
    }

    /// The seller refunds the buyer. The amount depends on the reason (see `Order.refundAmount`).
    func refundReturn(orderID: UUID) {
        guard let i = orders.firstIndex(where: { $0.id == orderID }),
              let request = orders[i].returnRequest, request.isPending else { return }
        // Read the amount first: reading orders[i] inside the write below is an exclusivity conflict (crash).
        let amount = orders[i].refundAmount(for: request.reason)
        orders[i].returnRequest?.status = .refunded(amount: amount, on: Date())
    }

    /// Sellers can decline only a change of mind. Purchase protection reasons always get a refund.
    func declineReturn(orderID: UUID, reason: String) {
        let reason = reason.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !reason.isEmpty, let i = orders.firstIndex(where: { $0.id == orderID }),
              let request = orders[i].returnRequest, request.isPending, !request.reason.isProtected else { return }
        orders[i].returnRequest?.status = .declined(reason: reason)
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
    var returnRequests: [Order] { mySales.filter { $0.returnRequest?.isPending == true } }
    var lowStock: [Listing] { myListings.filter { $0.status == .active && $0.stock <= 2 } }

    /// Sample history plus orders placed this session. Refunded orders don't count as sales.
    var sellerMonth: (gross: Double, orders: Int, payout: Double) {
        let live = mySales.filter { !$0.isRefunded && Calendar.current.isDate($0.placedAt, equalTo: Date(), toGranularity: .month) }
        let gross = 1_056.0 + live.reduce(0) { $0 + $1.subtotal }
        let payout = 98.40 + live.filter { $0.status == .delivered }.reduce(0) { $0 + $1.payout }
        return (gross, 22 + live.count, payout)
    }

    /// Non-refunded orders placed this session in the last 30 days.
    /// Orders seeded at launch are left out, so the admin sample numbers stay the same.
    var sessionOrders30Days: [Order] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? .distantPast
        return orders.filter { !launchOrderIDs.contains($0.id) && !$0.isRefunded && $0.placedAt >= cutoff }
    }

    /// Subtotal of non-refunded orders placed this session in the last 30 days.
    var sessionSales30Days: Double {
        sessionOrders30Days.reduce(0) { $0 + $1.subtotal }
    }

    /// Sales per week for the last four weeks, oldest first, ending with the current week.
    /// Each bar is sample history (it adds up to the $1,056 baseline in `sellerMonth`)
    /// plus this seller's real orders that week, so the chart matches the gross-sales tile
    /// and a new sale shows up in this week's bar.
    func weeklySales(today: Date = Date()) -> [ChartPoint] {
        let sampleHistory: [Double] = [214, 338, 291, 213]
        let calendar = Calendar.current
        guard let thisWeek = calendar.dateInterval(of: .weekOfYear, for: today)?.start else { return [] }
        return (0..<4).compactMap { index -> ChartPoint? in
            guard let start = calendar.date(byAdding: .weekOfYear, value: index - 3, to: thisWeek),
                  let end = calendar.date(byAdding: .weekOfYear, value: 1, to: start) else { return nil }
            let real = mySales.filter { !$0.isRefunded && $0.placedAt >= start && $0.placedAt < end }.reduce(0) { $0 + $1.subtotal }
            return ChartPoint(start.formatted(.dateTime.month(.abbreviated).day()), sampleHistory[index] + real)
        }
    }

    func submit(_ draft: ListingDraft) -> SubmissionResult {
        let issues = ListingValidator.issues(for: draft)
        guard issues.isEmpty, let price = draft.price, let category = draft.category else { return .blocked(issues) }

        let flagged = ListingValidator.flaggedTerm(in: draft)
        // Editing keeps the listing's history (ratings, age, stock, weight) instead of resetting it.
        let old = draft.editingID.flatMap { id in listings.first { $0.id == id } }
        // A paused (inactive) listing stays paused after an edit instead of going live.
        let wasPaused = old?.status == .inactive
        // A listing the admin rejected goes back to review when the seller resubmits it.
        let resubmitted = old?.status.isRejected == true
        // A listing still in admin review stays in review after an edit, keeping its reason.
        let pendingReason: String? = old.flatMap { $0.status.isPending ? ($0.status.reason ?? "") : nil }
        let status: ListingStatus = flagged.map { .pendingReview(reason: "Possible prohibited item: “\($0)”") }
            ?? pendingReason.map { ListingStatus.pendingReview(reason: $0.isEmpty ? "Edited while in review" : $0) }
            ?? (resubmitted ? .pendingReview(reason: "Resubmitted after changes") : (wasPaused ? .inactive : .active))
        let listing = Listing(
            id: draft.editingID ?? UUID(),
            title: draft.title.trimmingCharacters(in: .whitespacesAndNewlines),
            price: price, category: category, condition: draft.condition,
            details: draft.details.trimmingCharacters(in: .whitespacesAndNewlines),
            sellerID: currentSellerID,
            // A new business listing starts at 1 or more; an edit keeps 0 so a sold-out item stays sold out.
            stock: currentSellerKind == .business ? (old == nil ? max(1, draft.stock) : max(0, draft.stock)) : (old?.stock ?? 1),
            sku: draft.sku.isEmpty ? nil : draft.sku,
            symbol: draft.symbol ?? category.symbol,
            photos: draft.photos, status: status, createdAt: old?.createdAt ?? Date(),
            rating: old?.rating ?? 0, reviewCount: old?.reviewCount ?? 0, shipsInDays: old?.shipsInDays ?? 2,
            weightLb: old.map { $0.category == category ? $0.weightLb : category.typicalWeight } ?? category.typicalWeight,
            aiAssisted: draft.aiAssisted
        )
        if let i = listings.firstIndex(where: { $0.id == listing.id }) {
            listings[i] = listing
        } else {
            listings.insert(listing, at: 0)
        }
        if !status.isPending { autoApprovedToday.listings += 1 }
        return status.isPending ? .needsReview(listing, status.reason ?? "") : .published(listing)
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
    var photos: [ListingPhoto] = []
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
        photos = listing.photos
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
        if d.photos.isEmpty && d.symbol == nil { issues.append(.photo) }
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
