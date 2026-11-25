import SwiftUI

struct BuyerTabs: View {
    @Environment(MarketStore.self) private var store

    var body: some View {
        @Bindable var store = store
        TabView(selection: $store.buyerTab) {
            Tab("Home", systemImage: "house.fill", value: BuyerTab.home) { HomeView() }
            Tab("Search", systemImage: "magnifyingglass", value: BuyerTab.search) { SearchView() }
            Tab("Cart", systemImage: "cart.fill", value: BuyerTab.cart) { CartView() }
                .badge(store.cartCount)
            Tab("Orders", systemImage: "shippingbox.fill", value: BuyerTab.orders) { OrdersView() }
            Tab("Account", systemImage: "person.crop.circle.fill", value: BuyerTab.account) { AccountView() }
        }
        // Tab bar on iPhone; on iPad and Mac it can expand into a sidebar.
        .tabViewStyle(.sidebarAdaptable)
    }
}

struct HomeView: View {
    @Environment(MarketStore.self) private var store
    @Namespace private var zoom
    @State private var category: Category?

    private var filtered: [Listing] {
        store.activeListings.filter { category == nil || $0.category == category }
    }

    var body: some View {
        NavigationStack {
            ReadableScroll(maxWidth: Layout.wide) {
                VStack(alignment: .leading, spacing: 26) {
                    header
                    SearchFieldButton { store.buyerTab = .search }
                        .padding(.horizontal)
                    categoryChips
                    if category == nil { featured }
                    recentlyAdded
                    if category == nil { topSellers }
                    allListings
                }
                .padding(.vertical, 8)
                .animation(.smooth, value: category)
            }
            .background(Color.screenBackground)
            .toolbar(.hidden, for: .navigationBar)
            .marketDestinations(zoom)
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            CSWordmark(logoSize: 40, subtitle: "Hi \(store.firstName) · Deliver to \(store.deliveryArea)")
            Spacer()
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ChipButton(title: "All", selected: category == nil) { category = nil }
                ForEach(Category.allCases) { c in
                    ChipButton(title: c.title, symbol: c.symbol, selected: category == c) {
                        category = category == c ? nil : c
                    }
                }
            }
            .padding(.horizontal)
        }
        .sensoryFeedback(.selection, trigger: category)
    }

    private var featured: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Featured collections").padding(.horizontal)
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 14) {
                    ForEach(SampleData.collections) { c in
                        NavigationLink(value: CollectionRoute(id: c.id)) {
                            FeaturedCard(collection: c)
                                .zoomSource(id: c.id, in: zoom)
                        }
                        .buttonStyle(.plain)
                        .containerRelativeFrame(.horizontal) { width, _ in width - 48 }
                        .scrollTransition(axis: .horizontal) { view, phase in
                            view
                                .scaleEffect(phase.isIdentity ? 1 : 0.93)
                                .opacity(phase.isIdentity ? 1 : 0.75)
                        }
                    }
                }
                .scrollTargetLayout()
            }
            .contentMargins(.horizontal, 16, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
        }
    }

    private var recentlyAdded: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: category.map { "New in \($0.title)" } ?? "Recently added").padding(.horizontal)
            if filtered.isEmpty {
                Text("Nothing listed here yet.")
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .top, spacing: 14) {
                        ForEach(filtered.prefix(8)) { listing in
                            ListingCard(listing: listing, width: 156)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }

    private var topSellers: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Top-rated sellers").padding(.horizontal)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(store.sellers.sorted { $0.reviewCount > $1.reviewCount }.prefix(6)) { seller in
                        NavigationLink(value: SellerRoute(id: seller.id)) {
                            VStack(spacing: 8) {
                                SellerAvatar(seller: seller, size: 64)
                                Text(seller.name)
                                    .font(.caption.weight(.semibold))
                                    .lineLimit(2)
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: 84)
                                RatingLabel(rating: seller.rating, count: seller.reviewCount)
                                    .font(.caption2)
                            }
                            .padding(.vertical, 12)
                            .frame(minWidth: 108)
                            .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    private var allListings: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: category?.title ?? "All listings").padding(.horizontal)
            LazyVGrid(columns: Layout.listingColumns, spacing: 18) {
                ForEach(filtered) { listing in
                    ListingCard(listing: listing)
                }
            }
            .padding(.horizontal)
        }
    }
}

struct FeaturedCard: View {
    let collection: FeaturedCollection

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: collection.gradient, startPoint: .topLeading, endPoint: .bottomTrailing)
            GeometryReader { geo in
                ZStack {
                    ForEach(Array(collection.symbols.enumerated()), id: \.offset) { i, symbol in
                        Image(systemName: symbol)
                            .font(.system(size: [74, 54, 46][i % 3], weight: .regular))
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.white.opacity(0.9))
                            .rotationEffect(.degrees([-8, 10, -4][i % 3]))
                            .offset(x: [8, -58, 64][i % 3], y: [-14, 14, 22][i % 3])
                    }
                }
                .frame(width: geo.size.width * 0.5, height: geo.size.height * 0.5)
                .position(x: geo.size.width * 0.72, y: geo.size.height * 0.3)
            }
            LinearGradient(colors: [.clear, .black.opacity(0.35)], startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 6) {
                Text(collection.title)
                    .font(.system(.title2, design: .serif).weight(.bold))
                Text("\(collection.subtitle) · Explore →")
                    .font(.subheadline)
                    .opacity(0.9)
            }
            .foregroundStyle(.white)
            .padding(18)
        }
        .frame(minHeight: 210)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 14, y: 8)
        .accessibilityElement(children: .combine)
    }
}

struct CollectionView: View {
    @Environment(MarketStore.self) private var store
    let collectionID: String

    var body: some View {
        let collection = SampleData.collections.first { $0.id == collectionID }
        let items = store.activeListings.filter { collection?.categories.contains($0.category) ?? false }
        ReadableScroll(maxWidth: Layout.wide) {
            VStack(alignment: .leading, spacing: 18) {
                if let collection {
                    FeaturedCard(collection: collection)
                        .padding(.horizontal)
                }
                Text("\(items.count) \(items.count == 1 ? "item" : "items")")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
                LazyVGrid(columns: Layout.listingColumns, spacing: 18) {
                    ForEach(items) { ListingCard(listing: $0) }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .background(Color.screenBackground)
        .navigationTitle(collection?.title ?? "Collection")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct StorefrontView: View {
    @Environment(MarketStore.self) private var store
    let sellerID: UUID

    var body: some View {
        if let seller = store.seller(sellerID) {
            let items = store.listings(for: sellerID)
            ReadableScroll(maxWidth: Layout.wide) {
                VStack(alignment: .leading, spacing: 20) {
                    ZStack(alignment: .bottomLeading) {
                        LinearGradient(colors: [seller.monogramColor, seller.monogramColor.opacity(0.55)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                            .frame(height: 150)
                        SellerAvatar(seller: seller, size: 84)
                            .overlay(RoundedRectangle(cornerRadius: 84 * 0.28, style: .continuous).strokeBorder(.white, lineWidth: 3))
                            .offset(x: 16, y: 42)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            Text(seller.name).font(.title2.weight(.bold))
                            if seller.verified {
                                Image(systemName: "checkmark.seal.fill").foregroundStyle(Color.brand)
                                    .accessibilityLabel("Verified seller")
                            }
                        }
                        Text(seller.tagline).foregroundStyle(.secondary)
                        HStack(spacing: 12) {
                            RatingLabel(rating: seller.rating, count: seller.reviewCount)
                            Label(seller.location, systemImage: "mappin.and.ellipse")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        StatusPill(text: seller.kind.title, color: .secondary)
                            .padding(.top, 4)
                    }
                    .padding(.top, 40)
                    .padding(.horizontal)

                    SectionHeader(title: "Listings (\(items.count))").padding(.horizontal)
                    LazyVGrid(columns: Layout.listingColumns, spacing: 18) {
                        ForEach(items) { ListingCard(listing: $0) }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 24)
            }
            .background(Color.screenBackground)
            .ignoresSafeArea(edges: .top)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
