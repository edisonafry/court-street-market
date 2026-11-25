import SwiftUI

struct SearchView: View {
    @Environment(MarketStore.self) private var store
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Namespace private var zoom
    @FocusState private var focused: Bool

    @State private var query = ""
    @State private var category: Category?
    @State private var maxPrice: Double = 200
    @State private var conditions: Set<Condition> = Set(Condition.allCases)
    @State private var inStockOnly = true
    @State private var sort: SortOrder = .relevance
    @State private var showFilters = false

    enum SortOrder: String, CaseIterable, Identifiable {
        case relevance = "Relevance"
        case priceLow = "Price: low to high"
        case priceHigh = "Price: high to low"
        case newest = "Newest"
        case rating = "Top rated"
        var id: Self { self }
    }

    private var activeFilterCount: Int {
        var n = 0
        if category != nil { n += 1 }
        if maxPrice < 200 { n += 1 }
        if conditions.count < Condition.allCases.count { n += 1 }
        if !inStockOnly { n += 1 }
        return n
    }

    private var results: [Listing] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        let base = store.listings.filter { l in
            guard l.status == .active else { return false }
            if let category, l.category != category { return false }
            if l.price > maxPrice && maxPrice < 200 { return false }
            if !conditions.contains(l.condition) { return false }
            if inStockOnly && l.stock == 0 { return false }
            guard !q.isEmpty else { return true }
            let sellerName = store.seller(l.sellerID)?.name.lowercased() ?? ""
            return l.title.lowercased().contains(q) || l.details.lowercased().contains(q)
                || l.category.title.lowercased().contains(q) || sellerName.contains(q)
        }
        switch sort {
        case .relevance:
            return base.sorted { score($0, q) > score($1, q) }
        case .priceLow: return base.sorted { $0.price < $1.price }
        case .priceHigh: return base.sorted { $0.price > $1.price }
        case .newest: return base.sorted { $0.createdAt > $1.createdAt }
        case .rating: return base.sorted { $0.rating > $1.rating }
        }
    }

    private var matchingSellers: [Seller] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard q.count >= 2 else { return [] }
        return store.sellers.filter { $0.name.lowercased().contains(q) || $0.tagline.lowercased().contains(q) }
    }

    private func score(_ l: Listing, _ q: String) -> Int {
        guard !q.isEmpty else { return l.reviewCount }
        var s = 0
        if l.title.lowercased().hasPrefix(q) { s += 100 }
        if l.title.lowercased().contains(q) { s += 50 }
        if l.category.title.lowercased().contains(q) { s += 20 }
        return s + l.reviewCount / 10
    }

    var body: some View {
        NavigationStack {
            ReadableScroll(maxWidth: Layout.wide) {
                VStack(alignment: .leading, spacing: 16) {
                    searchField
                    quickChips
                    if showFilters { filterPanel.transition(.move(edge: .top).combined(with: .opacity)) }
                    if !matchingSellers.isEmpty { sellersRow }
                    resultsHeader
                    if results.isEmpty {
                        ContentUnavailableView {
                            Label("No matches", systemImage: "magnifyingglass")
                        } description: {
                            Text("Try a different search or reset your filters.")
                        } actions: {
                            if activeFilterCount > 0 {
                                Button("Reset filters", action: reset)
                            } else if !query.isEmpty {
                                Button("Clear search") { query = "" }
                            }
                        }
                        .padding(.top, 30)
                    } else {
                        if sizeClass == .regular {
                            LazyVGrid(columns: Layout.listingColumns, spacing: 18) {
                                ForEach(results) { ListingCard(listing: $0) }
                            }
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(results) { ListingRow(listing: $0) }
                            }
                        }
                    }
                }
                .padding()
                .animation(.smooth(duration: 0.3), value: showFilters)
                .animation(.smooth(duration: 0.3), value: results.map(\.id))
            }
            .scrollDismissesKeyboard(.immediately)
            .background(Color.screenBackground)
            .navigationTitle("Search")
            .marketDestinations(zoom)
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField("Search products or sellers…", text: $query)
                .focused($focused)
                .submitLabel(.search)
                .autocorrectionDisabled()
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 48)
        .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
            .strokeBorder(focused ? Color.brand : Color.hairline.opacity(0.6), lineWidth: focused ? 1.5 : 1))
    }

    private var quickChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ChipButton(title: activeFilterCount > 0 ? "Filters · \(activeFilterCount)" : "Filters",
                           symbol: "slider.horizontal.3", selected: showFilters || activeFilterCount > 0) {
                    showFilters.toggle()
                }
                ChipButton(title: "All", selected: category == nil) { category = nil }
                ForEach(Category.allCases) { c in
                    ChipButton(title: c.title, selected: category == c) { category = category == c ? nil : c }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: category)
    }

    private var maxPriceText: String {
        maxPrice >= 200 ? "Any price" : "Up to \(maxPrice.usdWhole)"
    }

    private var filterPanel: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Filters").font(.headline)
                Spacer()
                Button("Reset", action: reset).font(.subheadline.weight(.semibold))
            }

            HStack {
                Text("Category")
                Spacer()
                Picker("Category", selection: $category) {
                    Text("Any").tag(Category?.none)
                    ForEach(Category.allCases) { Text($0.title).tag(Category?.some($0)) }
                }
                .labelsHidden()
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Price")
                    Spacer()
                    Text(maxPriceText)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                Slider(value: $maxPrice, in: 10...200, step: 5)
                    .accessibilityLabel("Maximum price")
                    .accessibilityValue(maxPriceText)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Condition")
                HStack(spacing: 8) {
                    ForEach(Condition.allCases) { c in
                        ChipButton(title: c.rawValue, symbol: conditions.contains(c) ? "checkmark" : nil,
                                   selected: conditions.contains(c)) {
                            if conditions.contains(c) {
                                if conditions.count > 1 { conditions.remove(c) }
                            } else {
                                conditions.insert(c)
                            }
                        }
                    }
                }
            }

            Toggle("In stock only", isOn: $inStockOnly)

            Button("Apply filters · \(results.count) \(results.count == 1 ? "result" : "results")") {
                showFilters = false
                focused = false
            }
            .buttonStyle(.primary)
        }
        .card()
    }

    private var sellersRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Sellers").font(.headline)
            ForEach(matchingSellers) { seller in
                NavigationLink(value: SellerRoute(id: seller.id)) {
                    HStack(spacing: 12) {
                        SellerAvatar(seller: seller, size: 44)
                        VStack(alignment: .leading) {
                            Text(seller.name).font(.subheadline.weight(.semibold))
                            Text(seller.tagline).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                    }
                    .card(padding: 10)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var resultsHeader: some View {
        HStack {
            Text("\(results.count) \(results.count == 1 ? "result" : "results")")
                .font(.subheadline.weight(.semibold))
                .contentTransition(.numericText())
            Spacer()
            Menu {
                Picker("Sort", selection: $sort) {
                    ForEach(SortOrder.allCases) { Text($0.rawValue).tag($0) }
                }
            } label: {
                HStack(spacing: 4) {
                    Text("Sort: \(sort.rawValue)")
                    Image(systemName: "chevron.down")
                }
                .font(.subheadline)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
                .accessibilityLabel("Sort results, currently \(sort.rawValue)")
            }
        }
    }

    private func reset() {
        category = nil
        maxPrice = 200
        conditions = Set(Condition.allCases)
        inStockOnly = true
        sort = .relevance
    }
}
