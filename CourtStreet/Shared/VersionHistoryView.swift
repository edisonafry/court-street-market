import SwiftUI

/// What went into each prototype version. Shown only to the Admin role,
/// from Account → Version 1 scope → Version history.
/// Add an entry here whenever `AppVersion.prototype` goes up.
enum VersionHistory {
    struct Release: Identifiable {
        let version: String
        let date: String
        let changes: [String]
        var id: String { version }
    }

    static let releases: [Release] = [
        Release(version: "2.3", date: "Nov 30", changes: [
            "Project documentation cleanup; no changes to the app",
        ]),
        Release(version: "2.2.1", date: "Nov 30", changes: [
            "Project documentation cleanup; no changes to the app",
        ]),
        Release(version: "2.2", date: "Nov 30", changes: [
            "Buyer security pass: the shipping ZIP must match the state, so a buyer can't pick a no-tax state or a cheaper shipping zone",
            "Orders belong to the account that placed them; registering under another buyer's name no longer shows their orders and address",
            "Suspended or deactivated accounts can't sign in or place orders; registering with an existing account's email is refused",
            "New buyer accounts appear in Admin → Accounts",
            "Checkout re-checks the address, role, and account before placing an order; sold-out items can't be added to the cart",
            "Review stars are kept between 1 and 5; review comments and return notes are capped at 500 characters",
        ]),
        Release(version: "2.1", date: "Nov 25", changes: [
            "Editing a listing keeps its state: paused stays paused, in-review stays in review, and a resubmitted rejected listing goes back to admin review",
            "Paused listings say \"Not available right now\" instead of \"Sold out\"; Reactivate is hidden when there's no stock",
            "A buyer can rate an order only once; a declined change-of-mind return can be reopened under purchase protection",
            "Checkout explains a greyed-out Place order button; product pages explain Add to cart outside buyer mode",
            "\"Reset filters\" only shows when filters are on, otherwise \"Clear search\"",
            "Admin account rows have a visible actions menu",
            "Removed copy promising emails the demo never sends; \"distance zone\" instead of \"Zone N\"",
            "More VoiceOver labels and Dynamic Type fixes (sign-in, search, checkout item names, weekly chart)",
        ]),
        Release(version: "2.0", date: "Nov 24", changes: [
            "Tap a listing photo to open it full screen, for buyers (product page) and sellers (Listings and the Sell form)",
            "Pinch or double-tap to zoom, drag to pan, and swipe between a listing's photos",
            "Seller listing thumbnails show how many photos a listing has",
        ]),
        Release(version: "1.9", date: "Nov 24", changes: [
            "Listing assistant resets when the title or category changes",
            "Admin sales tiles, top categories, and top sellers count orders placed during the demo (refunds excluded)",
            "Reviewing an order updates the listing's star rating, not just the seller's",
            "Business sellers can set stock on inactive listings",
            "AI price suggestion uses the true middle price for an even number of similar items",
            "Clearer suspend and deactivate dialog",
            "Accessibility: bigger tap areas on search clear, sort menu, and View cart; checkout ZIP field grows with large text",
        ]),
        Release(version: "1.8", date: "Nov 24", changes: [
            "Real product photos on sample listings (openly licensed, credited in docs/photo-credits.md)",
            "Listings can have up to 6 photos; the first is the cover",
            "Product page photo gallery: swipe or tap through photos, with a \"1 of 3\" count",
            "Use demo photo adds a real sample photo for the chosen category",
        ]),
        Release(version: "1.7", date: "Nov 24", changes: [
            "Returns and refunds: buyers request a return on a delivered order, sellers refund or decline",
            "Purchase protection: damaged, wrong, or not-as-described items always get a full refund and free return label",
            "Small businesses take returns for any reason within 14 days; individual sellers only for protected reasons",
            "Seller types compared side by side, from sign-up and from Account",
            "Product page shows the seller's return policy",
            "Seller dashboard and Orders tab show return requests; refunds reverse the payout and return the service fee",
            "Version history added to the Version 1 scope screen (Admin only)",
        ]),
        Release(version: "1.6", date: "Nov 24", changes: [
            "Clearer stock message: \"Added the last N in stock\" or \"All N are already in your cart\"",
            "Full demo stress test of buyer, seller, and admin flows before PA4",
        ]),
        Release(version: "1.5", date: "Nov 24", changes: [
            "VoiceOver reads \"Verified seller\" on the product page",
            "Stock message counts what is already in the cart",
            "VoiceOver announces the chosen rejection reason",
            "44 pt Edit and Stock controls on seller listing rows",
            "44 pt Accept, Edit, and Ignore buttons on the AI suggestion card",
            "Reject is disabled for a reason that is only spaces or line breaks",
        ]),
        Release(version: "1.4", date: "Nov 24", changes: [
            "Saved items screen in Account, shown as a grid on iPad",
            "Recently viewed row on the product page (in-stock items only)",
            "Shipping label preview before buying a label",
            "Search results shown as a grid on iPad",
            "Cart and checkout ignore sold-out or deactivated items",
            "Cart explains when Express isn't available and the package ships Standard",
            "AI price suggestion asks the seller to set a price when there are no similar listings",
            "Clearer tax wording in the cart and checkout",
            "Order rows with several items show \"+ N more\"",
            "Seller weekly sales chart adds up to the gross-sales tile",
            "Admin account search shows \"No Results\" when nothing matches",
            "Seller order card and label show the buyer's name once",
            "Admin accounts say \"1 report\" instead of \"1 reports\"",
            "Accessibility: 44 pt tap targets, rating stars, and form fields named for VoiceOver",
            "Large text: search field, category chips, card titles, Home seller cards, and welcome title",
        ]),
        Release(version: "1.3", date: "Nov 23", changes: [
            "Shipping estimate on listing cards",
            "Spoken labels on icon-only buttons",
            "One fee name: \"Buyer fees\" for buyers, \"Service fees earned\" for admins",
            "Larger quantity stepper buttons",
        ]),
        Release(version: "1.2", date: "Nov 23", changes: [
            "\"More like this\" row on the product page (in-stock items only)",
        ]),
        Release(version: "1.1", date: "Nov 21–23", changes: [
            "General US marketplace (no longer limited to one city)",
            "Live shipping by weight, zone, and carrier, with Standard or Express and delivery dates",
            "State sales tax in the cart and checkout",
            "iPad layout with a sidebar and wider grids; Mac build (Designed for iPad)",
            "Top categories shown as labeled rows",
            "Purchase protection line in checkout",
            "Seven logic fixes from a code review (stock limits in the cart, listing edits keep ratings, and more)",
            "Prototype version shown to the Admin role",
        ]),
        Release(version: "1.0", date: "Nov 20", changes: [
            "First prototype with every Version 1 flow for buyers, sellers, and administrators",
            "Unified checkout with no buyer fees, order tracking, and ratings",
            "Listing from a phone photo with on-device AI description and price suggestions",
            "Automatic approval, exception review queue, and account governance",
            "Light and dark mode, 120 Hz animations on ProMotion",
        ]),
    ]
}

struct VersionHistoryView: View {
    var body: some View {
        List {
            ForEach(VersionHistory.releases) { release in
                Section {
                    ForEach(release.changes, id: \.self) { change in
                        Label {
                            Text(change).font(.subheadline)
                        } icon: {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.brand)
                        }
                    }
                } header: {
                    HStack {
                        Text("Version \(release.version)")
                        if release.version == AppVersion.prototype {
                            StatusPill(text: "Current", color: .brand)
                        }
                        Spacer()
                        Text(release.date)
                    }
                }
            }
        }
        .navigationTitle("Version history")
        .navigationBarTitleDisplayMode(.inline)
    }
}
