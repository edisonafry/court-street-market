import SwiftUI

struct ProductDetailView: View {
    @Environment(MarketStore.self) private var store
    let listingID: UUID

    @State private var quantity = 1
    @State private var tab: InfoTab = .details
    @State private var added = 0

    enum InfoTab: String, CaseIterable, Identifiable {
        case details = "Details", shipping = "Shipping", reviews = "Reviews"
        var id: Self { self }
    }

    private let heroHeight: CGFloat = 430

    var body: some View {
        if let listing = store.listing(listingID) {
            let seller = store.seller(listing.sellerID)
            ReadableScroll {
                VStack(spacing: 0) {
                    hero(listing)
                    content(listing, seller: seller)
                        .padding(20)
                        .background(
                            UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous)
                                .fill(Color(UIColor.systemBackground))
                        )
                        .offset(y: -28)
                        .padding(.bottom, -28)
                    moreLikeThis(listing)
                    recentlyViewedRow(listing)
                }
            }
            .task { store.noteViewed(listingID) }
            .background(Color(UIColor.systemBackground))
            .ignoresSafeArea(edges: .top)
            .scrollIndicators(.hidden)
            .safeAreaInset(edge: .bottom) { buyBar(listing) }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    ShareLink(item: "\(listing.title) – \(listing.price.usd) on Court Street Market") {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .accessibilityLabel("Share listing")
                    Button {
                        store.toggleSaved(listing.id)
                    } label: {
                        Image(systemName: store.saved.contains(listing.id) ? "heart.fill" : "heart")
                            .foregroundStyle(store.saved.contains(listing.id) ? .red : .primary)
                            .contentTransition(.symbolEffect(.replace))
                    }
                    .accessibilityLabel(store.saved.contains(listing.id) ? "Remove from saved" : "Save")
                }
            }
            .sensoryFeedback(.success, trigger: added)
        } else {
            ContentUnavailableView("Listing removed", systemImage: "questionmark.square.dashed",
                                   description: Text("This item is no longer available."))
        }
    }

    // Stretchy header: grows when pulled down.
    private func hero(_ listing: Listing) -> some View {
        GeometryReader { geo in
            let minY = geo.frame(in: .scrollView).minY
            ProductGallery(listing: listing)
                .frame(width: geo.size.width, height: heroHeight + max(0, minY))
                .offset(y: -max(0, minY))
        }
        .frame(height: heroHeight)
    }

    private func content(_ listing: Listing, seller: Seller?) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 8) {
                StatusPill(text: listing.category.title, color: .brand)
                StatusPill(text: listing.condition.rawValue, color: .secondary)
                if listing.aiAssisted {
                    StatusPill(text: "AI-assisted listing", color: .purple, symbol: "sparkles")
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(listing.title)
                    .font(.system(.title, design: .serif).weight(.bold))
                HStack {
                    Text(listing.price.usd).font(.title2.weight(.bold))
                    Spacer()
                    if listing.reviewCount > 0 {
                        RatingLabel(rating: listing.rating, count: listing.reviewCount)
                    }
                }
            }

            if let seller {
                NavigationLink(value: SellerRoute(id: seller.id)) {
                    HStack(spacing: 12) {
                        SellerAvatar(seller: seller, size: 44)
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 4) {
                                Text("Sold by \(seller.name)").font(.subheadline.weight(.semibold))
                                if seller.verified {
                                    Image(systemName: "checkmark.seal.fill").font(.caption).foregroundStyle(Color.brand)
                                        .accessibilityLabel("Verified seller")
                                }
                            }
                            Text("\(seller.location) · View shop →").font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                    .padding(12)
                    .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Quantity").font(.headline)
                    Text(quantityNote(listing))
                        .font(.caption)
                        .foregroundStyle(listing.stock <= 2 ? .orange : .secondary)
                }
                Spacer()
                QuantityStepper(value: $quantity, range: 1...max(1, listing.stock))
                    .disabled(!listing.isPurchasable)
            }

            Picker("Information", selection: $tab) {
                ForEach(InfoTab.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)

            Group {
                switch tab {
                case .details:
                    Text(listing.details)
                        .font(.body)
                        .fixedSize(horizontal: false, vertical: true)
                case .shipping:
                    VStack(alignment: .leading, spacing: 12) {
                        if let quote = store.shippingQuote(for: listing) {
                            infoRow("shippingbox", "\(quote.cost.usd) to \(store.shippingAddress.zip) via \(quote.service.rawValue)")
                            infoRow("calendar", quote.arrivalText)
                        }
                        if let seller {
                            infoRow("mappin.and.ellipse", "Ships from \(seller.location) · \(listing.weightLb.formatted(.number.precision(.fractionLength(0...1)))) lb")
                        }
                        infoRow("clock", "Ships within \(listing.shipsInDays) business days")
                        infoRow("location", "Tracking provided by USPS, UPS, or FedEx")
                        // Small businesses take returns for any reason; individual sellers only for protected reasons.
                        infoRow("arrow.uturn.backward", seller?.kind.returnPolicy ?? "Returns accepted within 14 days")
                        infoRow("checkmark.shield", "Purchase protection: full refund if it arrives damaged, wrong, or not as described")
                    }
                case .reviews:
                    reviewsList(sellerID: listing.sellerID)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .animation(.smooth, value: tab)

            Label("No buyer fees · Secure checkout", systemImage: "lock.shield.fill")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.top, 4)
        }
    }

    // Up to six other in-stock listings in the same category.
    /// Paused or in-review listings are not sold out, so don't show a stock count for them.
    private func quantityNote(_ listing: Listing) -> String {
        guard listing.status == .active else { return "Not available" }
        return listing.stock > 0 ? "\(listing.stock) in stock" : "Sold out"
    }

    private func unavailableTitle(_ listing: Listing) -> String {
        listing.status == .active ? "Sold out" : "Not available right now"
    }

    @ViewBuilder
    private func moreLikeThis(_ listing: Listing) -> some View {
        let similar = Array(store.activeListings
            .filter { $0.category == listing.category && $0.id != listing.id && $0.isPurchasable }
            .prefix(6))
        cardRow("More like this", similar)
    }

    // Recently viewed listings that can still be bought, most recent first, without the one on screen.
    @ViewBuilder
    private func recentlyViewedRow(_ listing: Listing) -> some View {
        let recent = store.recentlyViewed
            .compactMap { store.listing($0) }
            .filter { $0.isPurchasable && $0.id != listing.id }
        cardRow("Recently viewed", recent)
    }

    @ViewBuilder
    private func cardRow(_ title: String, _ items: [Listing]) -> some View {
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: title).padding(.horizontal, 20)
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .top, spacing: 14) {
                        ForEach(items) { ListingCard(listing: $0, width: 156) }
                    }
                    .padding(.horizontal, 20)
                }
            }
            .padding(.vertical, 20)
        }
    }

    private func infoRow(_ symbol: String, _ text: String) -> some View {
        Label {
            Text(text)
        } icon: {
            Image(systemName: symbol).foregroundStyle(Color.brand)
        }
    }

    @ViewBuilder
    private func reviewsList(sellerID: UUID) -> some View {
        let reviews = store.reviews[sellerID] ?? []
        if reviews.isEmpty {
            Text("No reviews yet.").foregroundStyle(.secondary)
        } else {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(reviews.prefix(4)) { review in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(review.author).font(.subheadline.weight(.semibold))
                            Spacer()
                            HStack(spacing: 1) {
                                ForEach(0..<5) { i in
                                    Image(systemName: i < review.stars ? "star.fill" : "star")
                                        .font(.caption2)
                                        .foregroundStyle(.orange)
                                }
                            }
                            .accessibilityLabel("\(review.stars) stars")
                        }
                        Text(review.comment).font(.subheadline)
                        Text(review.date.shortDate).font(.caption).foregroundStyle(.secondary)
                    }
                    Divider()
                }
            }
        }
    }

    private func buyBar(_ listing: Listing) -> some View {
        let inCart = store.cartItems.first { $0.line.listingID == listing.id }?.line.quantity ?? 0
        return VStack(spacing: 8) {
            if inCart > 0 {
                Button {
                    store.buyerTab = .cart
                } label: {
                    Label("\(inCart) in your cart · View cart", systemImage: "cart.fill")
                        .font(.footnote.weight(.semibold))
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .transition(.opacity)
            }
            if store.role != .buyer {
                Text("Sign in as a buyer to add items to your cart.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
            Button {
                // addToCart tops the cart up to the stock limit, so say what was actually added.
                let room = max(0, listing.stock - inCart)
                if store.addToCart(listing, quantity: quantity) {
                    added += 1
                    store.showToast("Added to cart", symbol: "cart.fill.badge.plus")
                } else if room == 0 {
                    store.showToast("All \(listing.stock) are already in your cart", symbol: "exclamationmark.circle.fill")
                } else {
                    added += 1
                    store.showToast("Added the last \(room) in stock", symbol: "cart.fill.badge.plus")
                }
            } label: {
                Text(listing.isPurchasable ? "Add to cart · \((listing.price * Double(quantity)).usd)" : unavailableTitle(listing))
                    .contentTransition(.numericText())
            }
            .buttonStyle(.primary)
            .disabled(!listing.isPurchasable || store.role != .buyer)
        }
        .frame(maxWidth: Layout.readable)
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 6)
        .background(.bar)
        .animation(.smooth, value: inCart)
    }
}
