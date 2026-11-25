import SwiftUI
import Charts

struct AdminTabs: View {
    @Environment(MarketStore.self) private var store

    var body: some View {
        @Bindable var store = store
        TabView(selection: $store.adminTab) {
            Tab("Overview", systemImage: "chart.line.uptrend.xyaxis", value: AdminTab.overview) { AdminOverviewView() }
            Tab("Approvals", systemImage: "checkmark.shield.fill", value: AdminTab.approvals) { AdminApprovalsView() }
                .badge(store.approvalCount)
            Tab("Accounts", systemImage: "person.2.fill", value: AdminTab.accounts) { AdminAccountsView() }
            Tab("Account", systemImage: "person.crop.circle.fill", value: AdminTab.account) { AccountView() }
        }
        // Tab bar on iPhone; on iPad and Mac it can expand into a sidebar.
        .tabViewStyle(.sidebarAdaptable)
    }
}

// MARK: - Overview (reports of actual results)

struct AdminOverviewView: View {
    @Environment(MarketStore.self) private var store
    @Environment(\.horizontalSizeClass) private var sizeClass

    private let revenue = [
        ChartPoint("Sep 29", 8_420), ChartPoint("Oct 6", 9_110), ChartPoint("Oct 13", 8_760), ChartPoint("Oct 20", 10_240),
        ChartPoint("Oct 27", 11_380), ChartPoint("Nov 3", 10_920), ChartPoint("Nov 10", 12_470), ChartPoint("Nov 17", 13_520),
    ]
    private struct CategorySales: Identifiable {
        let category: Category
        var sales: Double
        var id: Category { category }
    }
    private let sampleCategorySales = [
        CategorySales(category: .apparel, sales: 9_840), CategorySales(category: .books, sales: 8_210),
        CategorySales(category: .electronics, sales: 7_630), CategorySales(category: .furniture, sales: 5_120),
        CategorySales(category: .bags, sales: 4_480), CategorySales(category: .art, sales: 3_010),
    ]
    private let sampleSellerSales: [String: Double] = [
        "Mill Street Books": 6_420, "Northline Goods": 4_980, "Uptown Threads": 4_310,
        "Ridge Cycle Co.": 3_660, "Kiln & Co. Ceramics": 2_140,
    ]

    /// Sample categories plus this session's line subtotals, largest first.
    private var topCategories: [CategorySales] {
        var rows = sampleCategorySales
        for order in store.sessionOrders30Days {
            for line in order.lines {
                if let i = rows.firstIndex(where: { $0.category == line.category }) {
                    rows[i].sales += line.total
                } else {
                    rows.append(CategorySales(category: line.category, sales: line.total))
                }
            }
        }
        return rows.sorted { $0.sales > $1.sales }
    }

    /// Sample sellers plus this session's order subtotals, keyed by seller name.
    private var sellerSales: [String: Double] {
        var totals = sampleSellerSales
        for order in store.sessionOrders30Days {
            guard let name = store.sellers.first(where: { $0.id == order.sellerID })?.name else { continue }
            totals[name, default: 0] += order.subtotal
        }
        return totals
    }

    var body: some View {
        // Orders placed this session add to the sample numbers; the newest week gets the same amount.
        let session = store.sessionSales30Days
        let gmv = revenue.suffix(4).reduce(0) { $0 + $1.value } + session
        let chartPoints = revenue.enumerated().map { index, point in
            index == revenue.count - 1 ? ChartPoint(point.label, point.value + session) : point
        }
        NavigationStack {
            ReadableScroll(maxWidth: Layout.wide) {
                VStack(alignment: .leading, spacing: 20) {
                    LazyVGrid(columns: Layout.statColumns(sizeClass), spacing: 12) {
                        StatTile(title: "Sales volume (30 days)", value: gmv.usdWhole, symbol: "dollarsign.circle.fill")
                        StatTile(title: "Service fees earned", value: (gmv * MarketStore.serviceFeeRate).usdWhole,
                                 symbol: "percent", tint: .purple)
                        StatTile(title: "Active listings", value: (1_284 + store.activeListings.count).formatted(),
                                 symbol: "square.grid.2x2.fill", tint: .orange)
                        StatTile(title: "Active sellers", value: "214", symbol: "storefront.fill", tint: .blue)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Weekly sales volume").font(.headline)
                            Spacer()
                            StatusPill(text: "+18% vs. Oct", color: .brand, symbol: "arrow.up.right")
                        }
                        Chart(chartPoints) { point in
                            AreaMark(x: .value("Week", point.label), y: .value("Sales", point.value))
                                .foregroundStyle(LinearGradient(colors: [Color.brand.opacity(0.35), Color.brand.opacity(0.02)],
                                                                startPoint: .top, endPoint: .bottom))
                                .interpolationMethod(.catmullRom)
                            LineMark(x: .value("Week", point.label), y: .value("Sales", point.value))
                                .foregroundStyle(Color.brand)
                                .lineStyle(StrokeStyle(lineWidth: 2.5))
                                .interpolationMethod(.catmullRom)
                        }
                        .chartXAxis {
                            AxisMarks(values: .stride(by: 2)) { _ in AxisValueLabel() }
                        }
                        .chartYAxis {
                            AxisMarks(position: .leading) { value in
                                AxisGridLine()
                                AxisValueLabel {
                                    if let v = value.as(Double.self) { Text("$\(Int(v / 1000))k") }
                                }
                            }
                        }
                        .frame(height: 190)
                    }
                    .card()

                    topCategoriesCard

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Top sellers this month").font(.headline).padding(.bottom, 6)
                        ForEach(Array(sellerSales.sorted { $0.value > $1.value }.enumerated()), id: \.offset) { index, entry in
                            HStack(spacing: 12) {
                                Text("\(index + 1)").font(.headline.monospacedDigit()).foregroundStyle(.secondary).frame(width: 20)
                                if let seller = store.sellers.first(where: { $0.name == entry.key }) {
                                    SellerAvatar(seller: seller, size: 34)
                                }
                                Text(entry.key).font(.subheadline.weight(.semibold))
                                Spacer()
                                Text(entry.value.usdWhole).font(.subheadline.monospacedDigit())
                            }
                            .padding(.vertical, 6)
                            if index < sellerSales.count - 1 { Divider() }
                        }
                    }
                    .card()

                    automationCard
                    aiCard
                }
                .padding()
            }
            .background(Color.screenBackground)
            .navigationTitle("Marketplace")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { CSLogo(size: 30) }
            }
        }
    }

    /// One row per category: name and amount on a line, then a bar scaled to the top seller.
    /// Plain rows instead of a chart, so labels never collide with bars at any text size.
    private var topCategoriesCard: some View {
        let top = topCategories.map(\.sales).max() ?? 1
        let total = topCategories.reduce(0) { $0 + $1.sales }
        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text("Top categories").font(.headline)
                Spacer()
                Text("Last 30 days").font(.caption).foregroundStyle(.secondary)
            }
            ForEach(Array(topCategories.enumerated()), id: \.element.id) { index, item in
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Image(systemName: item.category.symbol)
                            .font(.caption)
                            .foregroundStyle(item.category.gradient[0])
                            .frame(width: 20)
                        Text(item.category.title).font(.subheadline)
                        Spacer()
                        Text("\(Int((item.sales / total * 100).rounded()))%")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                        Text(item.sales.usdWhole)
                            .font(.subheadline.weight(.semibold).monospacedDigit())
                            .frame(minWidth: 64, alignment: .trailing)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.primary.opacity(0.07))
                            Capsule()
                                .fill(item.category.gradient[0].gradient)
                                .frame(width: max(8, geo.size.width * item.sales / top))
                        }
                    }
                    .frame(height: 8)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(index + 1). \(item.category.title), \(item.sales.usdWhole)")
            }
        }
        .card()
    }

    private var automationCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Automation today").font(.headline)
            HStack(spacing: 12) {
                automationStat("\(store.autoApprovedToday.listings)", "listings auto-approved", "bolt.fill")
                automationStat("\(store.autoApprovedToday.sellers)", "sellers auto-onboarded", "person.badge.shield.checkmark.fill")
                automationStat("\(store.approvalCount)", "need a person", "person.fill.questionmark")
            }
            Button("Review queue") { store.adminTab = .approvals }
                .buttonStyle(.secondary)
        }
        .card()
    }

    private func automationStat(_ value: String, _ label: String, _ symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: symbol).foregroundStyle(Color.brand)
            Text(value).font(.title2.weight(.bold)).contentTransition(.numericText())
            Text(label).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var aiCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("AI business summary", systemImage: "sparkles").font(.headline)
                Spacer()
                ScopeBadge(scope: .deferred)
            }
            Text("The reports above show actual results. An AI summary that explains trends, gives recommendations, and suggests actions is planned for Version 2.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .card()
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
            .strokeBorder(style: StrokeStyle(lineWidth: 1.2, dash: [6, 4]))
            .foregroundStyle(.secondary.opacity(0.5)))
    }
}

// MARK: - Approvals (exceptions only)

struct AdminApprovalsView: View {
    @Environment(MarketStore.self) private var store
    @State private var segment: Segment = .listings
    @State private var rejecting: RejectTarget?

    enum Segment: String, CaseIterable, Identifiable {
        case listings = "Listings", sellers = "Sellers"
        var id: Self { self }
    }

    enum RejectTarget: Identifiable {
        case listing(Listing), application(SellerApplication)
        var id: UUID {
            switch self {
            case .listing(let l): l.id
            case .application(let a): a.id
            }
        }
        var title: String {
            switch self {
            case .listing(let l): l.title
            case .application(let a): a.businessName
            }
        }
    }

    var body: some View {
        NavigationStack {
            ReadableScroll {
                VStack(alignment: .leading, spacing: 14) {
                    Picker("Queue", selection: $segment) {
                        Text("Listings (\(store.pendingListings.count))").tag(Segment.listings)
                        Text("Sellers (\(store.pendingApplications.count))").tag(Segment.sellers)
                    }
                    .pickerStyle(.segmented)

                    Label("Only exceptions land here. Everything that passes automatic checks is approved without review.",
                          systemImage: "bolt.badge.checkmark.fill")
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    switch segment {
                    case .listings:
                        if store.pendingListings.isEmpty { caughtUp }
                        ForEach(store.pendingListings) { listing in
                            listingCard(listing).transition(.asymmetric(insertion: .opacity, removal: .move(edge: .trailing).combined(with: .opacity)))
                        }
                    case .sellers:
                        if store.pendingApplications.isEmpty { caughtUp }
                        ForEach(store.pendingApplications) { app in
                            applicationCard(app).transition(.asymmetric(insertion: .opacity, removal: .move(edge: .trailing).combined(with: .opacity)))
                        }
                    }

                    Text("Rejections require a reason. Sellers see your decision and reason on their listing.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.top, 4)
                }
                .padding()
                .animation(.smooth, value: store.pendingListings.map(\.id))
                .animation(.smooth, value: store.pendingApplications.map(\.id))
            }
            .background(Color.screenBackground)
            .navigationTitle("Approvals")
            .sheet(item: $rejecting) { target in
                RejectReasonSheet(title: target.title) { reason in
                    switch target {
                    case .listing(let l): store.rejectListing(l.id, reason: reason)
                    case .application(let a): store.decide(application: a.id, approve: false, reason: reason)
                    }
                    rejecting = nil
                    store.showToast("Rejected. The seller sees the reason on their listing.", symbol: "xmark.circle.fill")
                }
                .presentationDetents([.medium])
            }
        }
    }

    private var caughtUp: some View {
        ContentUnavailableView("All caught up", systemImage: "checkmark.seal",
                               description: Text("Nothing is waiting for review."))
            .padding(.vertical, 30)
    }

    private func listingCard(_ listing: Listing) -> some View {
        let seller = store.seller(listing.sellerID)
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                ProductArt(listing: listing, cornerRadius: 12).frame(width: 80, height: 80)
                VStack(alignment: .leading, spacing: 3) {
                    Text(listing.title).font(.headline)
                    Text("\(seller?.name ?? "") · \(listing.condition.rawValue)").font(.subheadline).foregroundStyle(.secondary)
                    Text(listing.price.usd).font(.subheadline.weight(.semibold))
                    Text("Submitted \(listing.createdAt.formatted(.relative(presentation: .named))) · \(listing.category.title)")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            Text(listing.details).font(.subheadline).lineLimit(3)
            VStack(alignment: .leading, spacing: 6) {
                check("Photo and description present", ok: true)
                check("Required fields valid", ok: true)
                check(listing.status.reason ?? "Policy check", ok: false)
            }
            decisionButtons(
                reject: { rejecting = .listing(listing) },
                approve: {
                    store.approveListing(listing.id)
                    store.showToast("Listing approved and live")
                },
                approveTitle: "Approve listing"
            )
        }
        .card()
    }

    private func applicationCard(_ app: SellerApplication) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(app.businessName).font(.headline)
                    Text("Seller application · \(app.submitted.shortDate)").font(.caption).foregroundStyle(.secondary)
                    Text("\(app.category) · \(app.location)").font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
                StatusPill(text: "Pending", color: .orange)
            }
            VStack(alignment: .leading, spacing: 6) {
                check(app.identityVerified ? "Identity verified" : "Identity not verified", ok: app.identityVerified)
                check(app.bankVerified ? "Bank details verified" : "Bank details not verified", ok: app.bankVerified)
            }
            Label(app.note, systemImage: "info.circle")
                .font(.footnote)
                .foregroundStyle(.orange)
            decisionButtons(
                reject: { rejecting = .application(app) },
                approve: {
                    store.decide(application: app.id, approve: true)
                    store.showToast("\(app.businessName) approved")
                },
                approveTitle: "Approve seller"
            )
        }
        .card()
    }

    private func check(_ text: String, ok: Bool) -> some View {
        Label {
            Text(text)
        } icon: {
            Image(systemName: ok ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .foregroundStyle(ok ? Color.brand : .orange)
        }
        .font(.subheadline)
    }

    private func decisionButtons(reject: @escaping () -> Void, approve: @escaping () -> Void, approveTitle: String) -> some View {
        HStack(spacing: 10) {
            Button("Reject", action: reject).buttonStyle(.secondary)
            Button(approveTitle, action: approve).buttonStyle(.primary)
        }
    }
}

struct RejectReasonSheet: View {
    let title: String
    var onReject: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var reason = ""

    private let presets = [
        "Item isn't allowed under marketplace policy.",
        "Photo doesn't match the description.",
        "Please add more detail to the description.",
        "Verification documents need to be resubmitted.",
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Common reasons") {
                    ForEach(presets, id: \.self) { preset in
                        Button {
                            reason = preset
                        } label: {
                            HStack {
                                Text(preset).foregroundStyle(.primary)
                                Spacer()
                                if reason == preset { Image(systemName: "checkmark").foregroundStyle(Color.brand) }
                            }
                            .accessibilityAddTraits(reason == preset ? .isSelected : [])
                        }
                    }
                }
                Section("Reason sent to the seller") {
                    TextField("Explain what needs to change", text: $reason, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Reject “\(title)”")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Reject") { onReject(reason.trimmingCharacters(in: .whitespacesAndNewlines)) }
                        .disabled(reason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .tint(.red)
                }
            }
        }
    }
}

// MARK: - Account governance

struct AdminAccountsView: View {
    @Environment(MarketStore.self) private var store
    @State private var query = ""
    @State private var confirming: (UserAccount, AccountStatus)?

    private var results: [UserAccount] {
        let q = query.lowercased()
        return store.accounts.filter { q.isEmpty || $0.name.lowercased().contains(q) || $0.email.lowercased().contains(q) }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(results) { account in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(account.name).font(.headline)
                                Text(account.email).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            StatusPill(text: account.status.rawValue, color: account.status.color)
                            Menu {
                                if account.status == .active {
                                    Button("Suspend", systemImage: "pause.circle") { confirming = (account, .suspended) }
                                } else {
                                    Button("Reactivate", systemImage: "play.circle") { store.setStatus(.active, account: account.id) }
                                }
                                if account.status != .deactivated {
                                    Button("Deactivate", systemImage: "xmark.circle", role: .destructive) { confirming = (account, .deactivated) }
                                }
                            } label: {
                                Image(systemName: "ellipsis.circle")
                                    .font(.title2)
                                    .frame(width: 44, height: 44)
                                    .contentShape(Rectangle())
                            }
                            .accessibilityLabel("Account actions for \(account.name)")
                        }
                        HStack(spacing: 14) {
                            Label(account.type, systemImage: "person.text.rectangle")
                            Label("\(account.orders) \(account.orders == 1 ? "order" : "orders")", systemImage: "bag")
                            if account.reports > 0 {
                                Label(account.reports == 1 ? "1 report" : "\(account.reports) reports", systemImage: "flag.fill").foregroundStyle(.orange)
                            }
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                    .swipeActions(edge: .trailing) {
                        if account.status == .active {
                            Button("Suspend") { confirming = (account, .suspended) }.tint(.orange)
                        } else {
                            Button("Reactivate") { store.setStatus(.active, account: account.id) }.tint(.brand)
                        }
                        if account.status != .deactivated {
                            Button("Deactivate", role: .destructive) { confirming = (account, .deactivated) }
                        }
                    }
                    .contextMenu {
                        Button("Suspend", systemImage: "pause.circle") { confirming = (account, .suspended) }
                        Button("Reactivate", systemImage: "play.circle") { store.setStatus(.active, account: account.id) }
                        Button("Deactivate", systemImage: "xmark.circle", role: .destructive) { confirming = (account, .deactivated) }
                    }
                }
            }
            .overlay {
                if results.isEmpty {
                    ContentUnavailableView.search(text: query)
                }
            }
            .searchable(text: $query, prompt: "Search name or email")
            .navigationTitle("Accounts")
            .confirmationDialog(
                confirming.map { "\($0.1 == .suspended ? "Suspend" : "Deactivate") \($0.0.name)?" } ?? "",
                isPresented: Binding(get: { confirming != nil }, set: { if !$0 { confirming = nil } }),
                titleVisibility: .visible
            ) {
                if let pending = confirming {
                    let (account, status) = pending
                    Button(status == .suspended ? "Suspend account" : "Deactivate account", role: .destructive) {
                        store.setStatus(status, account: account.id)
                        store.showToast("\(account.name) \(status.rawValue.lowercased())", symbol: "person.fill.xmark")
                    }
                }
            } message: {
                Text("This demo only changes the status shown here. Sign-in, buying and selling aren't blocked.")
            }
        }
    }
}
