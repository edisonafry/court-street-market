import SwiftUI

struct SellerListingsView: View {
    @Environment(MarketStore.self) private var store
    @State private var filter: Filter = .all
    @State private var editing: Listing?
    @State private var confirmDelete: Listing?

    enum Filter: String, CaseIterable, Identifiable {
        case all = "All", active = "Active", review = "In review", changes = "Needs changes", inactive = "Inactive"
        var id: Self { self }

        func matches(_ status: ListingStatus) -> Bool {
            switch self {
            case .all: true
            case .active: status == .active
            case .review: status.isPending
            case .changes: status.isRejected
            case .inactive: status == .inactive
            }
        }
    }

    private var items: [Listing] { store.myListings.filter { filter.matches($0.status) } }

    var body: some View {
        NavigationStack {
            ReadableScroll(maxWidth: Layout.wide) {
                VStack(spacing: 14) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Filter.allCases) { f in
                                let count = store.myListings.filter { f.matches($0.status) }.count
                                ChipButton(title: "\(f.rawValue) \(count)", selected: filter == f) { filter = f }
                            }
                        }
                    }
                    if items.isEmpty {
                        ContentUnavailableView("Nothing here", systemImage: "tray",
                                               description: Text("No listings match this filter."))
                            .padding(.top, 40)
                    }
                    ForEach(items) { listing in
                        SellerListingCard(listing: listing, onEdit: { editing = listing }, onDelete: { confirmDelete = listing })
                    }
                }
                .padding()
                .animation(.smooth, value: items.map(\.id))
            }
            .background(Color.screenBackground)
            .navigationTitle("My listings")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        store.sellerTab = .sell
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Create a listing")
                }
            }
            .sheet(item: $editing) { listing in
                CreateListingView(editing: listing, onDone: { editing = nil })
            }
            .confirmationDialog("Delete this listing?", isPresented: Binding(
                get: { confirmDelete != nil }, set: { if !$0 { confirmDelete = nil } }
            ), titleVisibility: .visible, presenting: confirmDelete) { listing in
                Button("Delete “\(listing.title)”", role: .destructive) {
                    withAnimation { store.deleteListing(listing.id) }
                    store.showToast("Listing deleted", symbol: "trash.fill")
                }
            } message: { _ in
                Text("Buyers will no longer see it. This can't be undone.")
            }
        }
    }
}

private struct SellerListingCard: View {
    @Environment(MarketStore.self) private var store
    let listing: Listing
    var onEdit: () -> Void
    var onDelete: () -> Void
    @State private var viewer: PhotoViewerItem?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                ProductArt(listing: listing, cornerRadius: 12)
                    .frame(width: 74, height: 74)
                    .overlay(alignment: .bottomTrailing) {
                        if listing.photos.count > 1 {
                            Text("\(listing.photos.count)")
                                .font(.caption2.weight(.bold))
                                .padding(.horizontal, 5).padding(.vertical, 2)
                                .background(.thinMaterial, in: Capsule())
                                .padding(4)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        guard !listing.photos.isEmpty else { return }
                        viewer = PhotoViewerItem(photos: listing.photos, title: listing.title)
                    }
                    .accessibilityElement()
                    .accessibilityLabel(listing.photos.isEmpty ? "No photo" : "\(listing.photos.count) photo\(listing.photos.count == 1 ? "" : "s")")
                    .accessibilityHint(listing.photos.isEmpty ? "" : "Double-tap to view full screen and zoom")
                    .accessibilityAddTraits(listing.photos.isEmpty ? .isImage : [.isImage, .isButton])
                    .photoViewer(item: $viewer)
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .top) {
                        Text(listing.title).font(.headline).lineLimit(2)
                        Spacer()
                        StatusPill(text: listing.status.title, color: listing.status.color)
                    }
                    Text(listing.price.usd).font(.subheadline.weight(.semibold))
                    HStack(spacing: 10) {
                        if store.currentSellerKind == .business {
                            Label("\(listing.stock) left", systemImage: "shippingbox")
                                .foregroundStyle(listing.stock <= 2 ? .orange : .secondary)
                        }
                        if let sku = listing.sku, store.currentSellerKind == .business {
                            Text(sku).monospaced()
                        }
                        if listing.aiAssisted {
                            Label("AI", systemImage: "sparkles").foregroundStyle(.purple)
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }

            if let reason = listing.status.reason {
                Label(reason, systemImage: listing.status.isRejected ? "exclamationmark.bubble.fill" : "hourglass")
                    .font(.footnote)
                    .foregroundStyle(listing.status.isRejected ? .red : .orange)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(listing.status.color.opacity(0.1), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            HStack(spacing: 8) {
                Button(listing.status.isRejected ? "Fix & resubmit" : "Edit", action: onEdit)
                    .buttonStyle(.bordered)
                    .tint(listing.status.isRejected ? .red : .brand)
                    .frame(minHeight: 44)
                if store.currentSellerKind == .business && (listing.status == .active || listing.status == .inactive) {
                    Stepper("Stock", value: Binding(
                        get: { listing.stock },
                        set: { var l = listing; l.stock = max(0, $0); store.updateListing(l) }
                    ), in: 0...999)
                    .labelsHidden()
                    .frame(minHeight: 44)
                    .accessibilityLabel("Stock for \(listing.title)")
                }
                Spacer()
                Menu {
                    if listing.status == .active {
                        Button("Deactivate", systemImage: "pause.circle") { store.setActive(false, listingID: listing.id) }
                    } else if listing.status == .inactive && listing.stock > 0 {
                        Button("Reactivate", systemImage: "play.circle") { store.setActive(true, listingID: listing.id) }
                    }
                    Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title3)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("More actions for \(listing.title)")
            }
        }
        .card(padding: 12)
    }
}

struct SellerOrdersView: View {
    @Environment(MarketStore.self) private var store
    @State private var segment: OrderStatusFilter = .toShip

    enum OrderStatusFilter: String, CaseIterable, Identifiable {
        case toShip = "To ship", inTransit = "In transit", delivered = "Delivered", returns = "Returns"
        var id: Self { self }
        func matches(_ order: Order) -> Bool {
            switch self {
            case .toShip: order.status == .placed
            case .inTransit: order.status == .shipped || order.status == .outForDelivery
            case .delivered: order.status == .delivered && order.returnRequest == nil
            case .returns: order.returnRequest != nil
            }
        }
    }

    var body: some View {
        let items = store.mySales.filter { segment.matches($0) }
        NavigationStack {
            ReadableScroll {
                VStack(spacing: 12) {
                    Picker("Status", selection: $segment) {
                        ForEach(OrderStatusFilter.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    if items.isEmpty {
                        ContentUnavailableView("All clear", systemImage: "checkmark.circle",
                                               description: Text("No orders in this status."))
                            .padding(.top, 40)
                    }
                    ForEach(items) { order in
                        NavigationLink(value: OrderRoute(id: order.id)) {
                            OrderRow(order: order, subtitle: order.buyerName)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
                .animation(.smooth, value: items.map(\.id))
            }
            .background(Color.screenBackground)
            .navigationTitle("Orders")
            .navigationDestination(for: OrderRoute.self) { SellerOrderDetailView(orderID: $0.id) }
        }
    }
}

struct SellerOrderDetailView: View {
    @Environment(MarketStore.self) private var store
    let orderID: UUID

    @State private var method: ShipMethod = .label
    @State private var carrier: Carrier = .usps
    @State private var tracking = ""
    @State private var decliningReturn = false
    @State private var declineReason = ""

    enum ShipMethod: String, CaseIterable, Identifiable {
        case label = "Buy a label", own = "Enter tracking"
        var id: Self { self }
    }

    var body: some View {
        if let order = store.order(orderID) {
            ReadableScroll {
                VStack(spacing: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(order.buyerName).font(.title3.weight(.bold))
                            Text(order.shipToLine)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        StatusPill(text: order.pillText, color: order.pillColor)
                    }
                    .card()

                    if let request = order.returnRequest {
                        returnCard(order, request)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(order.lines) { line in
                            HStack(spacing: 12) {
                                ProductArt(line: line).frame(width: 50, height: 50)
                                VStack(alignment: .leading) {
                                    Text(line.title).font(.subheadline.weight(.semibold))
                                    Text("Qty \(line.quantity)").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(line.total.usd)
                            }
                        }
                        Divider()
                        payoutRow("Item subtotal", order.subtotal.usd)
                        payoutRow("Service fee (\(Int(MarketStore.serviceFeeRate * 100))%)", "−\(order.serviceFee.usd)")
                        if order.isRefunded {
                            payoutRow("Refunded to buyer", "−\(order.subtotal.usd)")
                            payoutRow("Service fee returned", "+\(order.serviceFee.usd)")
                        }
                        HStack {
                            Text("Your payout").font(.headline)
                            Spacer()
                            Text(order.netPayout.usd).font(.headline).foregroundStyle(Color.brand)
                        }
                    }
                    .card()

                    if order.status == .placed {
                        shippingForm(order)
                    } else if order.returnRequest == nil, let c = order.carrier, let t = order.trackingNumber {
                        VStack(alignment: .leading, spacing: 8) {
                            Label(order.status == .delivered ? "Delivered to buyer" : "Shipped with \(c.rawValue)",
                                  systemImage: order.status == .delivered ? "checkmark.seal.fill" : "shippingbox.fill")
                                .font(.headline)
                                .foregroundStyle(order.status == .delivered ? Color.brand : .blue)
                            Text(t).font(.subheadline.monospaced()).textSelection(.enabled)
                            if order.labelPurchased {
                                Text("Label purchased through Court Street").font(.caption).foregroundStyle(.secondary)
                            }
                            if let next = order.status.next {
                                Button {
                                    store.advance(order.id)
                                } label: {
                                    Label("Demo: mark “\(next.title)”", systemImage: "forward.fill")
                                        .font(.footnote.weight(.semibold))
                                        .frame(minHeight: 44)
                                }
                                .buttonStyle(.bordered)
                                .tint(.secondary)
                                .padding(.top, 4)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .card()
                    }
                }
                .padding()
                .animation(.smooth, value: order.status)
                .animation(.smooth, value: order.returnRequest)
                .animation(.smooth, value: decliningReturn)
            }
            .background(Color.screenBackground)
            .navigationTitle("Order #\(order.number)")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    /// The buyer's return request and the seller's choice: refund, or (for a change of mind only) decline.
    @ViewBuilder
    private func returnCard(_ order: Order, _ request: ReturnRequest) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            switch request.status {
            case .requested:
                Label("Return requested", systemImage: "arrow.uturn.backward.circle.fill")
                    .font(.headline)
                    .foregroundStyle(.orange)
                Text("\(request.reason.rawValue) · \(request.requestedAt.shortDate)").font(.subheadline.weight(.semibold))
                if !request.note.isEmpty {
                    Text("“\(request.note)”").font(.subheadline).italic()
                }
                HStack {
                    Text("Refund to buyer")
                    Spacer()
                    Text(order.refundAmount(for: request.reason).usd).fontWeight(.semibold)
                }
                .font(.subheadline)
                Text(request.reason.isProtected
                     ? "Purchase protection covers this, so the buyer gets a full refund and a free return label. Your payout of \(order.payout.usd) is reversed and the service fee is returned to you."
                     : "A change of mind refunds the items and tax, not the original shipping, and the buyer pays to send it back. Your payout of \(order.payout.usd) is reversed and the service fee is returned to you.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if decliningReturn {
                    TextField("Why are you declining? The buyer sees this.", text: $declineReason, axis: .vertical)
                        .lineLimit(2...4)
                        .textFieldStyle(.roundedBorder)
                    Button("Send decline") {
                        store.declineReturn(orderID: order.id, reason: declineReason)
                        store.showToast("Return declined. The buyer sees the reason under Orders.", symbol: "xmark.circle.fill")
                        decliningReturn = false
                        declineReason = ""
                    }
                    .buttonStyle(.secondary)
                    .disabled(declineReason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    Button("Cancel") { decliningReturn = false }
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 44)
                } else {
                    Button("Refund \(order.refundAmount(for: request.reason).usd)") {
                        store.refundReturn(orderID: order.id)
                        store.showToast("Refund sent to the buyer", symbol: "arrow.uturn.backward.circle.fill")
                    }
                    .buttonStyle(.primary)
                    if !request.reason.isProtected {
                        Button("Decline return") { decliningReturn = true }
                            .buttonStyle(.secondary)
                    }
                }
            case .refunded(let amount, let date):
                Label("Refunded \(amount.usd)", systemImage: "checkmark.circle.fill")
                    .font(.headline)
                    .foregroundStyle(Color.brand)
                Text("\(request.reason.rawValue). Refunded \(date.shortDate). The service fee was returned to you.")
                    .font(.subheadline)
            case .declined(let reason):
                Label("Return declined", systemImage: "xmark.circle.fill")
                    .font(.headline)
                    .foregroundStyle(.red)
                Text("\(request.reason.rawValue). You told the buyer: “\(reason)”").font(.subheadline)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private func payoutRow(_ title: String, _ value: String) -> some View {
        HStack { Text(title); Spacer(); Text(value).monospacedDigit() }
            .font(.subheadline)
            .foregroundStyle(.secondary)
    }

    private func shippingForm(_ order: Order) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Ship this order").font(.headline)
            Picker("Method", selection: $method) {
                ForEach(ShipMethod.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)

            if let service = order.shippingService, let pounds = order.billablePounds, let zone = order.shippingZone {
                Text("Buyer paid \(order.shipping.usd) for \(service.rawValue) · \(pounds) lb · distance zone \(zone)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Picker("Carrier", selection: $carrier) {
                ForEach(Carrier.allCases) { c in
                    Text(method == .label ? "\(c.rawValue) · \(order.labelPrice(c).usd)" : c.rawValue).tag(c)
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
            .onAppear { if let c = order.shippingService?.carrier { carrier = c } }

            if method == .own {
                TextField("Tracking number", text: $tracking)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)
                    .font(.body.monospaced())
            }

            if method == .label {
                labelPreview(order, carrier: carrier)
            }

            Button {
                store.ship(order.id, carrier: carrier,
                           trackingNumber: method == .own ? tracking.trimmingCharacters(in: .whitespaces) : nil,
                           buyLabel: method == .label)
                store.showToast(method == .label ? "Label purchased. Demo only: nothing is printed or emailed" : "Tracking added. The buyer sees it under Orders.",
                                symbol: "shippingbox.fill")
            } label: {
                Text(method == .label ? "Buy & print label · \(order.labelPrice(carrier).usd)" : "Mark as shipped")
            }
            .buttonStyle(.primary)
            .disabled(method == .own && tracking.trimmingCharacters(in: .whitespaces).count < 8)
        }
        .card()
    }

    /// Display-only mock of a shipping label. Nothing is printed from here.
    private func labelPreview(_ order: Order, carrier: Carrier) -> some View {
        let seller = store.seller(order.sellerID)
        return VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Ship from").font(.caption2.weight(.bold)).foregroundStyle(.secondary)
                if let seller {
                    Text(seller.name)
                    Text("\(seller.location) \(seller.zip)")
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Ship to").font(.caption2.weight(.bold)).foregroundStyle(.secondary)
                Text(order.buyerName)
                Text(order.shipToLine)
            }
            Divider()
            HStack {
                Text(carrier.rawValue).font(.body.weight(.bold))
                Spacer()
                if let pounds = order.billablePounds {
                    Text("\(pounds) lb")
                }
            }
        }
        .font(.footnote.monospaced())
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [5, 3]))
                .foregroundStyle(.secondary)
        )
    }
}
