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
        FeaturedCollection(id: "campus", title: "Back on campus",
                           subtitle: "Textbooks, calculators, and gear for class",
                           symbols: ["books.vertical.fill", "headphones", "plus.forwardslash.minus"],
                           gradient: [Color(hex: 0x51627E), Color(hex: 0x1F2736)],
                           categories: [.books, .electronics]),
        FeaturedCollection(id: "makers", title: "Made in Athens",
                           subtitle: "Ceramics, prints, and handmade goods",
                           symbols: ["paintpalette.fill", "leaf.fill", "photo.artframe"],
                           gradient: [Color(hex: 0x9A6A9E), Color(hex: 0x4A2A52)],
                           categories: [.art]),
        FeaturedCollection(id: "moving", title: "Apartment move-in",
                           subtitle: "Furniture and home goods near Court Street",
                           symbols: ["sofa.fill", "chair.lounge.fill", "refrigerator.fill"],
                           gradient: [Color(hex: 0xD47A5A), Color(hex: 0x7C3524)],
                           categories: [.furniture, .home]),
    ]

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
                               tagline: "Bags and everyday carry, sewn in Athens", location: "Athens, OH",
                               rating: 4.8, reviewCount: 132, verified: true, joined: .daysAgo(640),
                               monogramColor: Color(hex: 0x7D6A49))
        let threads = Seller(id: UUID(), name: "Uptown Threads", kind: .business,
                             tagline: "Vintage and screen-printed apparel", location: "Athens, OH",
                             rating: 4.7, reviewCount: 88, verified: true, joined: .daysAgo(410),
                             monogramColor: Color(hex: 0x0E4F40))
        let books = Seller(id: UUID(), name: "Mill Street Books", kind: .business,
                           tagline: "Used textbooks and local authors", location: "Athens, OH",
                           rating: 4.9, reviewCount: 214, verified: true, joined: .daysAgo(900),
                           monogramColor: Color(hex: 0x7A4A22))
        let ceramics = Seller(id: UUID(), name: "Hocking Valley Ceramics", kind: .business,
                              tagline: "Wheel-thrown stoneware", location: "Nelsonville, OH",
                              rating: 5.0, reviewCount: 47, verified: true, joined: .daysAgo(300),
                              monogramColor: Color(hex: 0x52305A))
        let cycle = Seller(id: UUID(), name: "Ridge Cycle Co.", kind: .business,
                           tagline: "Refurbished bikes and outdoor gear", location: "Athens, OH",
                           rating: 4.6, reviewCount: 63, verified: true, joined: .daysAgo(520),
                           monogramColor: Color(hex: 0x34491A))
        let jordan = Seller(id: UUID(), name: "Jordan P.", kind: .individual,
                            tagline: "Graduating senior clearing out", location: "Athens, OH",
                            rating: 4.9, reviewCount: 12, verified: false, joined: .daysAgo(200),
                            monogramColor: Color(hex: 0x232C3D))
        let avery = Seller(id: UUID(), name: "Avery K.", kind: .individual,
                           tagline: "Apartment move-out sale", location: "Athens, OH",
                           rating: 4.7, reviewCount: 9, verified: false, joined: .daysAgo(120),
                           monogramColor: Color(hex: 0x8C3F2B))

        func item(_ title: String, _ price: Double, _ cat: Category, _ cond: Condition, _ seller: Seller,
                  _ symbol: String, stock: Int = 1, sku: String? = nil, days: Double, rating: Double = 4.8,
                  reviews: Int = 0, ship: Double = 4.99, status: ListingStatus = .active, _ details: String) -> Listing {
            Listing(id: UUID(), title: title, price: price, category: cat, condition: cond, details: details,
                    sellerID: seller.id, stock: stock, sku: sku, symbol: symbol, photo: nil, status: status,
                    createdAt: .daysAgo(days), rating: rating, reviewCount: reviews, shipsInDays: 2,
                    shippingCost: ship)
        }

        let daypack = item("Canvas daypack", 48, .bags, .new, northline, "backpack.fill", stock: 12, sku: "NLG-DP-SND", days: 0.3, rating: 4.9, reviews: 32,
                           "Cotton canvas, 18 L, padded laptop sleeve. Sewn in Athens with a water-resistant lining and leather pulls.")
        let tote = item("Waxed market tote", 36, .bags, .new, northline, "bag.fill", stock: 2, sku: "NLG-TT-OLV", days: 4, rating: 4.8, reviews: 19,
                        "Waxed canvas tote with an interior pocket and reinforced handles. Olive.")
        let wallet = item("Leather card wallet", 22, .bags, .new, northline, "wallet.pass.fill", stock: 9, sku: "NLG-WL-BRN", days: 9, rating: 4.7, reviews: 41,
                          "Slim vegetable-tanned leather wallet with four card slots.")
        let sling = item("Ripstop sling bag", 30, .bags, .new, northline, "bag.fill", stock: 0, sku: "NLG-SL-BLK", days: 14, rating: 4.6, reviews: 11,
                         status: .rejected(reason: "Photo doesn't match the description. Please upload a photo of the sling bag."),
                         "Lightweight ripstop sling with a hidden back pocket.")
        let crewneck = item("Green crewneck sweatshirt", 34, .apparel, .new, threads, "tshirt.fill", stock: 6, days: 1, rating: 4.8, reviews: 27,
                            "Heavyweight fleece crewneck in forest green. Screen-printed in Athens.")
        let denim = item("Vintage denim jacket", 45, .apparel, .used, avery, "hanger", days: 2, rating: 4.7, reviews: 3,
                         "Broken-in 90s denim jacket, men's medium. No rips or stains.")
        let accounting = item("Intro to Financial Accounting, 4th ed.", 40, .books, .used, books, "book.closed.fill", stock: 3, days: 3, rating: 4.9, reviews: 56, ship: 3.99,
                              "Required for ACCT 1010. Light highlighting in the first three chapters.")
        let poetry = item("Appalachian poetry collection", 12, .books, .likeNew, books, "text.book.closed.fill", stock: 4, days: 6, rating: 5.0, reviews: 8, ship: 3.99,
                          "Paperback anthology of regional poets. Like new.")
        let headphones = item("Noise-cancelling headphones", 120, .electronics, .used, jordan, "headphones", days: 1.5, rating: 4.9, reviews: 4,
                              "Over-ear wireless headphones with case and cable. Battery still lasts all day.")
        let calculator = item("TI-84 Plus graphing calculator", 55, .electronics, .used, jordan, "plus.forwardslash.minus", days: 5, rating: 4.9, reviews: 4,
                              "Works perfectly, includes cover and fresh batteries.")
        let fridge = item("Compact mini fridge", 70, .home, .used, avery, "refrigerator.fill", days: 2.5, rating: 4.7, reviews: 3, ship: 0,
                          "3.1 cu ft with freezer compartment. Local pickup only near Court Street.")
        let lamp = item("Adjustable desk lamp", 25, .home, .likeNew, avery, "lamp.desk.fill", days: 7, rating: 4.7, reviews: 3,
                        "LED desk lamp with three brightness levels and a USB port.")
        let mugs = item("Stoneware mug set (4)", 32, .home, .new, ceramics, "mug.fill", stock: 5, days: 0.8, rating: 5.0, reviews: 22,
                        "Four 12 oz mugs glazed in river green. Dishwasher safe.")
        let planter = item("Hand-thrown planter", 28, .art, .new, ceramics, "leaf.fill", stock: 7, days: 3.5, rating: 5.0, reviews: 15,
                           "Speckled stoneware planter with drainage hole and saucer.")
        let print = item("Court Street letterpress print", 18, .art, .new, ceramics, "photo.artframe", stock: 10, days: 8, rating: 4.9, reviews: 10, ship: 2.99,
                         "8×10 letterpress print of uptown Athens on cotton paper.")
        let bike = item("Refurbished hybrid bike", 180, .outdoor, .used, cycle, "bicycle", stock: 2, days: 1.2, rating: 4.6, reviews: 18, ship: 0,
                        "Tuned up with new tires and brake pads. 54 cm frame. Pickup at the shop.")
        let hammock = item("Packable camping hammock", 30, .outdoor, .new, cycle, "tent.fill", stock: 8, days: 10, rating: 4.5, reviews: 9,
                           "Parachute nylon hammock with tree straps. Great for Strouds Run.")
        let armchair = item("Mid-century armchair", 85, .furniture, .used, avery, "chair.lounge.fill", days: 4.5, rating: 4.7, reviews: 3, ship: 0,
                            "Walnut frame with green upholstery. Local pickup.")
        let shelf = item("Five-shelf bookcase", 60, .furniture, .used, jordan, "cabinet.fill", days: 6.5, rating: 4.9, reviews: 4, ship: 0,
                         "Sturdy laminate bookcase, easy to disassemble.")
        let barCart = item("Brass bar cart", 65, .furniture, .used, jordan, "cabinet.fill", days: 0.2, rating: 0, reviews: 0, ship: 0,
                           status: .pendingReview(reason: "Possible prohibited item: “alcohol”"),
                           "Two-tier brass cart. Comes with a set of alcohol glasses and a bottle opener.")
        let jersey = item("Replica football jersey", 25, .apparel, .used, avery, "tshirt.fill", days: 0.1, rating: 0, reviews: 0,
                          status: .pendingReview(reason: "Possible prohibited item: “replica”"),
                          "Replica jersey, size large. Worn twice.")

        let listings = [daypack, tote, wallet, sling, crewneck, denim, accounting, poetry, headphones, calculator,
                        fridge, lamp, mugs, planter, print, bike, hammock, armchair, shelf, barCart, jersey]

        let reviewPool: [Review] = [
            Review(author: "Maya R.", stars: 5, comment: "Exactly as described and shipped the next day.", date: .daysAgo(3)),
            Review(author: "Chris T.", stars: 5, comment: "Met up on Court Street, super easy.", date: .daysAgo(8)),
            Review(author: "Sam L.", stars: 4, comment: "Great quality. Took a few days to ship.", date: .daysAgo(15)),
        ]
        var reviews: [UUID: [Review]] = [:]
        for s in [northline, threads, books, ceramics, cycle, jordan, avery] { reviews[s.id] = reviewPool }

        func line(_ l: Listing, qty: Int = 1) -> OrderLine {
            OrderLine(listingID: l.id, title: l.title, price: l.price, quantity: qty, symbol: l.symbol, category: l.category)
        }

        let buyerAddress = "Victor Alvarez\n12 Court St, Apt 3\nAthens, OH 45701"
        let orders: [Order] = [
            Order(id: UUID(), number: "CS-1044", buyerName: "Victor Alvarez", sellerID: cycle.id, lines: [line(hammock)],
                  shipping: 4.99, payment: .applePay, address: buyerAddress, placedAt: .daysAgo(2), status: .shipped,
                  carrier: .ups, trackingNumber: "1Z84Y61W0372654190"),
            Order(id: UUID(), number: "CS-1038", buyerName: "Victor Alvarez", sellerID: books.id, lines: [line(accounting)],
                  shipping: 3.99, payment: .card, address: buyerAddress, placedAt: .daysAgo(9), status: .delivered,
                  carrier: .usps, trackingNumber: "9400111202555842761234"),
            Order(id: UUID(), number: "CS-1042", buyerName: "Alex Morgan", sellerID: northline.id, lines: [line(daypack)],
                  shipping: 4.99, payment: .card, address: "Alex Morgan\n45 Mill St\nAthens, OH 45701", placedAt: .daysAgo(0.6), status: .placed),
            Order(id: UUID(), number: "CS-1040", buyerName: "Jamie Lee", sellerID: northline.id, lines: [line(wallet, qty: 2)],
                  shipping: 4.99, payment: .paypal, address: "Jamie Lee\n8 Union St\nAthens, OH 45701", placedAt: .daysAgo(1.4), status: .placed),
            Order(id: UUID(), number: "CS-1036", buyerName: "Priya Shah", sellerID: northline.id, lines: [line(tote)],
                  shipping: 4.99, payment: .applePay, address: "Priya Shah\n101 Richland Ave\nAthens, OH 45701", placedAt: .daysAgo(2.2), status: .placed),
            Order(id: UUID(), number: "CS-1029", buyerName: "Noah Kim", sellerID: northline.id, lines: [line(daypack)],
                  shipping: 4.99, payment: .card, address: "Noah Kim\n22 Stewart St\nAthens, OH 45701", placedAt: .daysAgo(6), status: .delivered,
                  carrier: .usps, trackingNumber: "9400111202555842760987", labelPurchased: true),
        ]

        let applications = [
            SellerApplication(businessName: "Field & Form", category: "Handmade home goods", location: "Nelsonville, OH",
                              submitted: .daysAgo(1), identityVerified: true, bankVerified: false,
                              note: "Bank account name doesn't match the business name."),
            SellerApplication(businessName: "Campus Kicks", category: "Sneakers and streetwear", location: "Athens, OH",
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

        return Seed(sellers: [northline, threads, books, ceramics, cycle, jordan, avery], listings: listings,
                      reviews: reviews, orders: orders, applications: applications, accounts: accounts,
                      currentSellerID: northline.id)
    }
}
