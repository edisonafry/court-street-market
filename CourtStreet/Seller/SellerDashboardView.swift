import SwiftUI
import Charts

struct SellerTabs: View {
    @Environment(MarketStore.self) private var store

    var body: some View {
        @Bindable var store = store
        TabView(selection: $store.sellerTab) {
            Tab("Overview", systemImage: "chart.bar.fill", value: SellerTab.overview) { SellerDashboardView() }
            Tab("Listings", systemImage: "square.grid.2x2.fill", value: SellerTab.listings) { SellerListingsView() }
            Tab("Sell", systemImage: "plus.circle.fill", value: SellerTab.sell) { CreateListingView() }
            Tab("Orders", systemImage: "shippingbox.fill", value: SellerTab.orders) { SellerOrdersView() }
                .badge(store.ordersToShip.count + store.returnRequests.count)
            Tab("Account", systemImage: "person.crop.circle.fill", value: SellerTab.account) { AccountView() }
        }
        // Tab bar on iPhone; on iPad and Mac it can expand into a sidebar.
        .tabViewStyle(.sidebarAdaptable)
    }
}

struct SellerDashboardView: View {
    @Environment(MarketStore.self) private var store
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        let seller = store.currentSeller
        let month = store.sellerMonth
        let weekly = store.weeklySales()
        NavigationStack {
            ReadableScroll(maxWidth: Layout.wide) {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 14) {
                        SellerAvatar(seller: seller, size: 58)
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 5) {
                                Text(seller.name).font(.title2.weight(.bold))
                                if seller.verified {
                                    Image(systemName: "checkmark.seal.fill")
                                        .foregroundStyle(Color.brand)
                                        .accessibilityLabel("Verified seller")
                                }
                            }
                            Text("\(seller.kind.title) · Overview for \(Date().formatted(.dateTime.month(.wide)))")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }

                    LazyVGrid(columns: Layout.statColumns(sizeClass), spacing: 12) {
                        StatTile(title: "Gross sales this month", value: month.gross.usdWhole, symbol: "dollarsign.circle.fill")
                        StatTile(title: "Orders", value: "\(month.orders)", symbol: "bag.fill", tint: .blue)
                        StatTile(title: "Active listings", value: "\(store.myListings.filter { $0.status == .active }.count)",
                                 symbol: "square.grid.2x2.fill", tint: .orange)
                        StatTile(title: "Available payout", value: month.payout.usd, symbol: "banknote.fill", tint: .purple)
                    }

                    attention

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Weekly sales").font(.headline)
                            Spacer()
                            Text("Actual results").font(.caption).foregroundStyle(.secondary)
                        }
                        Chart(weekly) { point in
                            BarMark(x: .value("Week", point.label), y: .value("Sales", point.value))
                                .foregroundStyle(Color.brand.gradient)
                                .cornerRadius(6)
                                .annotation(position: .top) {
                                    Text(point.value.usdWhole).font(.caption2).foregroundStyle(.secondary)
                                }
                        }
                        .chartYAxis(.hidden)
                        .frame(height: 160)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(weeklySummary(weekly))
                    }
                    .card()

                    if let latest = store.mySales.first {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Latest order").font(.headline)
                            NavigationLink(value: OrderRoute(id: latest.id)) {
                                OrderRow(order: latest, subtitle: latest.buyerName)
                            }
                            .buttonStyle(.plain)
                            Button("View all orders") { store.sellerTab = .orders }
                                .buttonStyle(.secondary)
                        }
                    }

                    Label("Service fee: \(Int(MarketStore.serviceFeeRate * 100))% of each sale, shown before you list and on every order.",
                          systemImage: "percent")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding()
            }
            .background(Color.screenBackground)
            .navigationTitle("Overview")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: OrderRoute.self) { SellerOrderDetailView(orderID: $0.id) }
            .safeAreaInset(edge: .bottom) {
                Button {
                    store.sellerTab = .sell
                } label: {
                    Label("Create a listing", systemImage: "plus")
                }
                .buttonStyle(.primary)
                .frame(maxWidth: Layout.readable)
                .padding(.horizontal)
                .padding(.vertical, 10)
                .background(.bar)
            }
        }
    }

    /// VoiceOver summary of the weekly bars: each week's label and sales, then the total.
    private func weeklySummary(_ weekly: [ChartPoint]) -> String {
        let weeks = weekly.map { "\($0.label) \($0.value.usdWhole)" }.joined(separator: ", ")
        let total = weekly.reduce(0) { $0 + $1.value }
        return "Weekly sales: \(weeks). Total \(total.usdWhole)."
    }

    private var attention: some View {
        let rejected = store.myListings.filter(\.status.isRejected).count
        let pending = store.myListings.filter(\.status.isPending).count
        return VStack(alignment: .leading, spacing: 4) {
            Text("Needs your attention").font(.headline).padding(.bottom, 6)
            attentionRow("Orders to ship", count: store.ordersToShip.count, symbol: "shippingbox", tint: .blue) { store.sellerTab = .orders }
            Divider()
            if !store.returnRequests.isEmpty {
                attentionRow("Return requests", count: store.returnRequests.count, symbol: "arrow.uturn.backward.circle", tint: .orange) { store.sellerTab = .orders }
                Divider()
            }
            attentionRow("Low or sold-out items", count: store.lowStock.count, symbol: "exclamationmark.triangle", tint: .orange) { store.sellerTab = .listings }
            Divider()
            attentionRow("Listings needing changes", count: rejected, symbol: "xmark.octagon", tint: .red) { store.sellerTab = .listings }
            if pending > 0 {
                Divider()
                attentionRow("In admin review", count: pending, symbol: "hourglass", tint: .secondary) { store.sellerTab = .listings }
            }
        }
        .card()
    }

    private func attentionRow(_ title: String, count: Int, symbol: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Label(title, systemImage: symbol).foregroundStyle(count > 0 ? tint : .secondary)
                Spacer()
                Text("\(count)").fontWeight(.semibold)
                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
            }
            .font(.subheadline)
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
