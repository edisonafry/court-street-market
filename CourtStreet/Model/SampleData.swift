import SwiftUI

struct FeaturedCollection: Identifiable {
    let id: String
    var title: String
    var subtitle: String
    var symbols: [String]
    var gradient: [Color]
    var categories: [Category]
}

enum SampleData {
    static let collections: [FeaturedCollection] = [
        FeaturedCollection(id: "essentials", title: "Everyday essentials",
                           subtitle: "Useful finds from independent makers",
                           symbols: ["backpack.fill", "mug.fill", "lamp.desk.fill"],
                           gradient: [Color(hex: 0x00694E), Color(hex: 0x00402F)],
                           categories: [.bags, .home]),
        FeaturedCollection(id: "campus", title: "Back to school",
                           subtitle: "Textbooks, calculators, and gear for class",
                           symbols: ["books.vertical.fill", "headphones", "plus.forwardslash.minus"],
                           gradient: [Color(hex: 0x51627E), Color(hex: 0x1F2736)],
                           categories: [.books, .electronics]),
        FeaturedCollection(id: "makers", title: "Small-batch makers",
                           subtitle: "Ceramics, prints, and handmade goods",
                           symbols: ["paintpalette.fill", "leaf.fill", "photo.artframe"],
                           gradient: [Color(hex: 0x9A6A9E), Color(hex: 0x4A2A52)],
                           categories: [.art]),
        FeaturedCollection(id: "moving", title: "Moving in",
                           subtitle: "Furniture and home goods for a new place",
                           symbols: ["sofa.fill", "chair.lounge.fill", "refrigerator.fill"],
                           gradient: [Color(hex: 0xD47A5A), Color(hex: 0x7C3524)],
                           categories: [.furniture, .home]),
    ]

    /// The sample buyer's default shipping address.
    static let buyerAddress = PostalAddress(name: "Victor Alvarez", street: "2150 N Lincoln Ave, Apt 3",
                                            city: "Chicago", state: "IL", zip: "60614")

    struct Seed {
        var sellers: [Seller]
        var listings: [Listing]
        var reviews: [UUID: [Review]]
        var orders: [Order]
        var applications: [SellerApplication]
        var accounts: [UserAccount]
        var currentSellerID: UUID
    }

    static func make() -> Seed {
        let northline = Seller(id: UUID(), name: "Northline Goods", kind: .business,
                               tagline: "Bags and everyday carry, sewn in small batches", location: "Portland, OR", zip: "97214",
                               rating: 4.8, reviewCount: 132, verified: true, joined: .daysAgo(640),
                               monogramColor: Color(hex: 0x7D6A49))
        let threads = Seller(id: UUID(), name: "Uptown Threads", kind: .business,
                             tagline: "Vintage and screen-printed apparel", location: "Brooklyn, NY", zip: "11211",
                             rating: 4.7, reviewCount: 88, verified: true, joined: .daysAgo(410),
                             monogramColor: Color(hex: 0x0E4F40))
        let books = Seller(id: UUID(), name: "Mill Street Books", kind: .business,
                           tagline: "Used textbooks and independent authors", location: "Ann Arbor, MI", zip: "48104",
                           rating: 4.9, reviewCount: 214, verified: true, joined: .daysAgo(900),
                           monogramColor: Color(hex: 0x7A4A22))
        let ceramics = Seller(id: UUID(), name: "Kiln & Co. Ceramics", kind: .business,
                              tagline: "Wheel-thrown stoneware", location: "Asheville, NC", zip: "28801",
                              rating: 5.0, reviewCount: 47, verified: true, joined: .daysAgo(300),
                              monogramColor: Color(hex: 0x52305A))
        let cycle = Seller(id: UUID(), name: "Ridge Cycle Co.", kind: .business,
                           tagline: "Refurbished bikes and outdoor gear", location: "Denver, CO", zip: "80205",
                           rating: 4.6, reviewCount: 63, verified: true, joined: .daysAgo(520),
                           monogramColor: Color(hex: 0x34491A))
        let jordan = Seller(id: UUID(), name: "Jordan P.", kind: .individual,
                            tagline: "Graduating senior clearing out", location: "Austin, TX", zip: "78705",
                            rating: 4.9, reviewCount: 12, verified: false, joined: .daysAgo(200),
                            monogramColor: Color(hex: 0x232C3D))
        let avery = Seller(id: UUID(), name: "Avery K.", kind: .individual,
                           tagline: "Apartment move-out sale", location: "Columbus, OH", zip: "43201",
                           rating: 4.7, reviewCount: 9, verified: false, joined: .daysAgo(120),
                           monogramColor: Color(hex: 0x8C3F2B))
        let sellers = [northline, threads, books, ceramics, cycle, jordan, avery]

        func item(_ title: String, _ price: Double, _ cat: Category, _ cond: Condition, _ seller: Seller,
                  _ symbol: String, stock: Int = 1, sku: String? = nil, days: Double, rating: Double = 4.8,
                  reviews: Int = 0, lb: Double, status: ListingStatus = .active, photos: [String] = [],
                  _ details: String) -> Listing {
            Listing(id: UUID(), title: title, price: price, category: cat, condition: cond, details: details,
                    sellerID: seller.id, stock: stock, sku: sku, symbol: symbol,
                    photos: photos.map { .asset("listing-\($0)") }, status: status,
                    createdAt: .daysAgo(days), rating: rating, reviewCount: reviews, shipsInDays: 2,
                    weightLb: lb)
        }

        let daypack = item("Canvas daypack", 48, .bags, .new, northline, "backpack.fill", stock: 12, sku: "NLG-DP-SND", days: 11, rating: 4.9, reviews: 32, lb: 2.4,
                           "Cotton canvas, 18 L, padded laptop sleeve. Water-resistant lining and leather pulls.")
        let tote = item("Waxed market tote", 36, .bags, .new, northline, "bag.fill", stock: 2, sku: "NLG-TT-OLV", days: 4, rating: 4.8, reviews: 19, lb: 1.6, photos: ["tote", "tote-2"],
                        "Waxed canvas tote with an interior pocket and reinforced handles. Brown with a natural base.")
        let wallet = item("Leather phone sleeve", 22, .bags, .new, northline, "wallet.pass.fill", stock: 9, sku: "NLG-WL-BRN", days: 9, rating: 4.7, reviews: 41, lb: 0.3, photos: ["wallet"],
                          "Hand-stitched vegetable-tanned leather sleeve that fits most phones.")
        let sling = item("Ripstop sling bag", 30, .bags, .new, northline, "bag.fill", stock: 0, sku: "NLG-SL-BLK", days: 14, rating: 4.6, reviews: 11, lb: 1.0,
                         status: .rejected(reason: "Photo doesn't match the description. Please upload a photo of the sling bag."),
                         "Lightweight ripstop sling with a hidden back pocket.")
        let crewneck = item("Green crewneck sweatshirt", 34, .apparel, .new, threads, "tshirt.fill", stock: 6, days: 13, rating: 4.8, reviews: 27, lb: 1.4,
                            "Heavyweight fleece crewneck in forest green. Screen-printed in house.")
        let denim = item("Vintage denim jacket", 45, .apparel, .used, avery, "hanger", days: 2, rating: 4.7, reviews: 3, lb: 2.0, photos: ["denim"],
                         "Short-sleeve denim jacket, men's medium. No rips or stains.")
        let accounting = item("Intro to Financial Accounting, 4th ed.", 40, .books, .used, books, "book.closed.fill", stock: 3, days: 3, rating: 4.9, reviews: 56, lb: 3.2,
                              "Common intro accounting text. Light highlighting in the first three chapters.")
        let poetry = item("Contemporary poetry anthology", 12, .books, .likeNew, books, "text.book.closed.fill", stock: 4, days: 6, rating: 5.0, reviews: 8, lb: 0.8, photos: ["poetry"],
                          "Paperback anthology of contemporary American poets. Like new.")
        let headphones = item("Noise-cancelling headphones", 120, .electronics, .used, jordan, "headphones", days: 1.5, rating: 4.9, reviews: 4, lb: 1.5, photos: ["headphones", "headphones-2"],
                              "Over-ear wireless headphones with case and cable. Battery still lasts all day.")
        let calculator = item("Graphing calculator", 55, .electronics, .used, jordan, "plus.forwardslash.minus", days: 5, rating: 4.9, reviews: 4, lb: 0.9, photos: ["calculator", "calculator-2"],
                              "Works perfectly for calculus and stats. Includes cover and fresh batteries.")
        let fridge = item("Compact mini fridge", 70, .home, .used, avery, "refrigerator.fill", days: 2.5, rating: 4.7, reviews: 3, lb: 42, photos: ["fridge"],
                          "3.1 cu ft with freezer compartment. Ships boxed and padded.")
        let lamp = item("Sculptural desk lamp", 25, .home, .likeNew, avery, "lamp.desk.fill", days: 7, rating: 4.7, reviews: 3, lb: 3.0, photos: ["lamp"],
                        "White LED desk lamp with a bent-metal arm and three brightness levels.")
        let mugs = item("Stoneware mug set (4)", 32, .home, .new, ceramics, "mug.fill", stock: 5, days: 12, rating: 5.0, reviews: 22, lb: 6.5,
                        "Four 12 oz mugs glazed in river green. Dishwasher safe.")
        let planter = item("Hand-thrown planter", 28, .art, .new, ceramics, "leaf.fill", stock: 7, days: 3.5, rating: 5.0, reviews: 15, lb: 4.0, photos: ["planter", "planter-2"],
                           "White-glazed stoneware planter with a drainage hole and saucer.")
        let print = item("Main Street letterpress print", 18, .art, .new, ceramics, "photo.artframe", stock: 10, days: 8, rating: 4.9, reviews: 10, lb: 0.6,
                         "8×10 letterpress print of a classic downtown storefront on cotton paper.")
        let bike = item("Refurbished hybrid bike", 180, .outdoor, .used, cycle, "bicycle", stock: 2, days: 1.2, rating: 4.6, reviews: 18, lb: 32, photos: ["bike", "bike-2"],
                        "Tuned up with new tires and brake pads. 54 cm frame. Ships 85% assembled.")
        let hammock = item("Packable camping hammock", 30, .outdoor, .new, cycle, "tent.fill", stock: 8, days: 10, rating: 4.5, reviews: 9, lb: 1.6, photos: ["hammock", "hammock-2"],
                           "Parachute nylon hammock with tree straps. Packs down to the size of a water bottle.")
        let armchair = item("Modernist sling chair", 85, .furniture, .used, avery, "chair.lounge.fill", days: 4.5, rating: 4.7, reviews: 3, lb: 38, photos: ["armchair", "armchair-2"],
                            "Bauhaus-style chrome tube frame with an orange canvas sling seat. Ships freight-wrapped.")
        let shelf = item("Five-shelf bookcase", 60, .furniture, .used, jordan, "cabinet.fill", days: 6.5, rating: 4.9, reviews: 4, lb: 45, photos: ["shelf"],
                         "Sturdy wooden bookcase. Books not included. Ships flat-packed.")
        let barCart = item("Brass bar cart", 65, .furniture, .used, jordan, "cabinet.fill", days: 0.2, rating: 0, reviews: 0, lb: 30,
                           status: .pendingReview(reason: "Possible prohibited item: “alcohol”"),
                           "Two-tier brass cart. Comes with a set of alcohol glasses and a bottle opener.")
        let jersey = item("Replica football jersey", 25, .apparel, .used, avery, "tshirt.fill", days: 0.1, rating: 0, reviews: 0, lb: 0.8,
                          status: .pendingReview(reason: "Possible prohibited item: “replica”"),
                          "Replica jersey, size large. Worn twice.")

        let listings = [daypack, tote, wallet, sling, crewneck, denim, accounting, poetry, headphones, calculator,
                        fridge, lamp, mugs, planter, print, bike, hammock, armchair, shelf, barCart, jersey]

        let reviewPool: [Review] = [
            Review(author: "Maya R.", stars: 5, comment: "Exactly as described and shipped the next day.", date: .daysAgo(3)),
            Review(author: "Chris T.", stars: 5, comment: "Packed really carefully and arrived early.", date: .daysAgo(8)),
            Review(author: "Sam L.", stars: 4, comment: "Great quality. Took a few days to ship.", date: .daysAgo(15)),
        ]
        var reviews: [UUID: [Review]] = [:]
        for s in sellers { reviews[s.id] = reviewPool }

        /// Builds a past order with shipping and tax worked out the same way checkout does.
        func order(_ number: String, to address: PostalAddress, from seller: Seller, _ items: [(Listing, Int)],
                   payment: PaymentMethod, daysAgo: Double, status: OrderStatus,
                   tracking: String? = nil, labelPurchased: Bool = false) -> Order {
            let lines = items.map { l, qty in
                OrderLine(listingID: l.id, title: l.title, price: l.price, quantity: qty, symbol: l.symbol, category: l.category,
                          photo: l.photos.first)
            }
            let weight = items.reduce(0) { $0 + $1.0.weightLb * Double($1.1) }
            let placed = Date.daysAgo(daysAgo)
            let quote = ShippingCalculator.quote(weight: weight, fromState: seller.state, fromZIP: seller.zip,
                                                 to: address, speed: .standard, handlingDays: 2, now: placed)
            var o = Order(id: UUID(), number: number, buyerName: address.name, sellerID: seller.id, lines: lines,
                          shipping: quote.cost, payment: payment, address: address.formatted, placedAt: placed,
                          status: status, carrier: status == .placed ? nil : quote.service.carrier,
                          trackingNumber: tracking, labelPurchased: labelPurchased)
            o.tax = SalesTax.amount(on: lines.reduce(0) { $0 + $1.total }, state: address.state)
            o.shippingService = quote.service
            o.shippingZone = quote.zone
            o.billablePounds = quote.billablePounds
            return o
        }

        let alex = PostalAddress(name: "Alex Morgan", street: "418 N 36th St", city: "Seattle", state: "WA", zip: "98103")
        let jamie = PostalAddress(name: "Jamie Lee", street: "2930 University Ave", city: "San Diego", state: "CA", zip: "92104")
        let priya = PostalAddress(name: "Priya Shah", street: "1600 S Congress Ave", city: "Austin", state: "TX", zip: "78704")
        let noah = PostalAddress(name: "Noah Kim", street: "77 Harvard Ave", city: "Boston", state: "MA", zip: "02134")

        // A pending return so the seller's Returns tab has something to act on in the demo.
        var noahOrder = order("CS-1029", to: noah, from: northline, [(daypack, 1)], payment: .card, daysAgo: 6,
                              status: .delivered, tracking: "9400111202555842760987", labelPurchased: true)
        noahOrder.returnRequest = ReturnRequest(reason: .changedMind, note: "I needed something bigger for my laptop.",
                                                requestedAt: .daysAgo(0.5))

        let orders: [Order] = [
            order("CS-1044", to: buyerAddress, from: cycle, [(hammock, 1)], payment: .applePay, daysAgo: 2,
                  status: .shipped, tracking: "9400111202555842769921"),
            order("CS-1038", to: buyerAddress, from: books, [(accounting, 1)], payment: .card, daysAgo: 9,
                  status: .delivered, tracking: "9400111202555842761234"),
            // From an individual seller, so the buyer sees the narrower return options.
            order("CS-1033", to: buyerAddress, from: jordan, [(calculator, 1)], payment: .paypal, daysAgo: 7,
                  status: .delivered, tracking: "9400111202555842765550"),
            order("CS-1042", to: alex, from: northline, [(daypack, 1)], payment: .card, daysAgo: 0.6, status: .placed),
            order("CS-1040", to: jamie, from: northline, [(wallet, 2)], payment: .paypal, daysAgo: 1.4, status: .placed),
            order("CS-1036", to: priya, from: northline, [(tote, 1)], payment: .applePay, daysAgo: 2.2, status: .placed),
            noahOrder,
        ]

        let applications = [
            SellerApplication(businessName: "Field & Form", category: "Handmade home goods", location: "Santa Fe, NM",
                              submitted: .daysAgo(1), identityVerified: true, bankVerified: false,
                              note: "Bank account name doesn't match the business name."),
            SellerApplication(businessName: "Campus Kicks", category: "Sneakers and streetwear", location: "Atlanta, GA",
                              submitted: .daysAgo(2), identityVerified: false, bankVerified: true,
                              note: "ID document photo was unreadable."),
        ]

        let accounts = [
            UserAccount(name: "Victor Alvarez", email: "victor.a@example.com", type: "Buyer", joined: .daysAgo(380), orders: 14, reports: 0),
            UserAccount(name: "Northline Goods", email: "hello@northline.example", type: "Small business", joined: .daysAgo(640), orders: 312, reports: 0),
            UserAccount(name: "Jordan P.", email: "jordan.p@example.com", type: "Individual seller", joined: .daysAgo(200), orders: 9, reports: 1),
            UserAccount(name: "Avery K.", email: "avery.k@example.com", type: "Individual seller", joined: .daysAgo(120), orders: 6, reports: 2),
            UserAccount(name: "Alex Morgan", email: "alex.m@example.com", type: "Buyer", joined: .daysAgo(60), orders: 3, reports: 0),
            UserAccount(name: "QuickDeals4U", email: "deals4u@example.net", type: "Individual seller", joined: .daysAgo(4), orders: 0, reports: 5, status: .suspended),
            UserAccount(name: "Mill Street Books", email: "orders@millstreet.example", type: "Small business", joined: .daysAgo(900), orders: 640, reports: 0),
        ]

        return Seed(sellers: sellers, listings: listings,
                    reviews: reviews, orders: orders, applications: applications, accounts: accounts,
                    currentSellerID: northline.id)
    }
}
