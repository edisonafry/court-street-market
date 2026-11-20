import SwiftUI

struct CartView: View {
    @Environment(MarketStore.self) private var store
    @Namespace private var zoom
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if store.cart.isEmpty {
                    ContentUnavailableView {
                        Label("Your cart is empty", systemImage: "cart")
                    } description: {
                        Text("Find something you love from sellers around Athens.")
                    } actions: {
                        Button("Browse listings") { store.buyerTab = .home }
                            .buttonStyle(.borderedProminent)
                    }
                } else {
                    cartContent
                }
            }
            .background(Color.screenBackground)
            .navigationTitle("Cart")
            .navigationDestination(for: CheckoutRoute.self) { _ in
                CheckoutView(onFinished: { path = NavigationPath() })
            }
            .marketDestinations(zoom)
        }
    }

    private var groupedBySeller: [(seller: Seller, items: [(line: CartLine, listing: Listing)])] {
        Dictionary(grouping: store.cartItems, by: { $0.listing.sellerID })
            .compactMap { id, items in store.seller(id).map { ($0, items) } }
            .sorted { $0.seller.name < $1.seller.name }
    }

    private var cartContent: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(groupedBySeller, id: \.seller.id) { group in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 8) {
                            SellerAvatar(seller: group.seller, size: 26)
                            Text("Ships from \(group.seller.name)").font(.subheadline.weight(.semibold))
                        }
                        ForEach(group.items, id: \.line.id) { item in
                            CartLineRow(listing: item.listing, quantity: item.line.quantity)
                            if item.line.id != group.items.last?.line.id { Divider() }
                        }
                    }
                    .card()
                }

                SummaryCard(subtotal: store.cartSubtotal, shipping: store.cartShipping)

                Text("Items from different sellers ship separately. You check out once.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            NavigationLink(value: CheckoutRoute()) {
                Text("Checkout · \(store.cartTotal.usd)")
            }
            .buttonStyle(.primary)
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(.bar)
        }
    }
}

private struct CartLineRow: View {
    @Environment(MarketStore.self) private var store
    let listing: Listing
    let quantity: Int

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            NavigationLink(value: ListingRoute(id: listing.id)) {
                ProductArt(listing: listing, cornerRadius: 12)
                    .frame(width: 76, height: 76)
            }
            .buttonStyle(.plain)
            VStack(alignment: .leading, spacing: 6) {
                Text(listing.title).font(.subheadline.weight(.semibold)).lineLimit(2)
                Text(listing.price.usd).font(.subheadline).foregroundStyle(.secondary)
                HStack {
                    QuantityStepper(
                        value: Binding(get: { quantity }, set: { store.setQuantity($0, for: listing.id) }),
                        range: 1...max(1, listing.stock)
                    )
                    .scaleEffect(0.9, anchor: .leading)
                    Spacer()
                    Button(role: .destructive) {
                        withAnimation(.smooth) { store.removeFromCart(listing.id) }
                    } label: {
                        Image(systemName: "trash")
                    }
                    .accessibilityLabel("Remove \(listing.title)")
                }
            }
        }
    }
}

struct SummaryCard: View {
    let subtotal: Double
    let shipping: Double

    var body: some View {
        VStack(spacing: 10) {
            row("Subtotal", subtotal.usd)
            row("Shipping", shipping == 0 ? "Free / pickup" : shipping.usd)
            HStack {
                Text("Buyer fees")
                Spacer()
                Text("$0.00").foregroundStyle(Color.brand).fontWeight(.semibold)
            }
            .font(.subheadline)
            Divider()
            HStack {
                Text("Total").font(.headline)
                Spacer()
                Text((subtotal + shipping).usd).font(.title3.weight(.bold)).contentTransition(.numericText())
            }
        }
        .card()
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value).monospacedDigit()
        }
        .font(.subheadline)
    }
}

struct CheckoutView: View {
    @Environment(MarketStore.self) private var store
    var onFinished: () -> Void

    @State private var payment: PaymentMethod = .applePay
    @State private var editingAddress = false
    @State private var processing = false
    @State private var placedOrders: [Order] = []
    @State private var showConfirmation = false

    var body: some View {
        @Bindable var store = store
        ScrollView {
            VStack(spacing: 16) {
                stepHeader

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label("Ship to", systemImage: "mappin.circle.fill").font(.headline)
                        Spacer()
                        Button(editingAddress ? "Done" : "Edit") { editingAddress.toggle() }
                            .font(.subheadline.weight(.semibold))
                    }
                    if editingAddress {
                        TextField("Address", text: $store.shippingAddress, axis: .vertical)
                            .lineLimit(3...4)
                            .textFieldStyle(.roundedBorder)
                    } else {
                        Text(store.shippingAddress).foregroundStyle(.secondary)
                    }
                }
                .card()

                VStack(alignment: .leading, spacing: 10) {
                    Label("Payment", systemImage: "creditcard.fill").font(.headline)
                    ForEach(PaymentMethod.allCases) { method in
                        Button {
                            payment = method
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: method.symbol)
                                    .font(.title3)
                                    .frame(width: 32)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(method.rawValue).font(.subheadline.weight(.semibold))
                                    Text(method.detail).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: payment == method ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(payment == method ? Color.brand : .secondary)
                            }
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .strokeBorder(payment == method ? Color.brand : Color.hairline.opacity(0.5),
                                                  lineWidth: payment == method ? 2 : 1)
                            )
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(payment == method ? .isSelected : [])
                    }
                }
                .card()
                .sensoryFeedback(.selection, trigger: payment)

                VStack(alignment: .leading, spacing: 10) {
                    Label("Items (\(store.cartCount))", systemImage: "bag.fill").font(.headline)
                    ForEach(store.cartItems, id: \.line.id) { item in
                        HStack(spacing: 10) {
                            ProductArt(listing: item.listing, cornerRadius: 8).frame(width: 40, height: 40)
                            Text(item.listing.title).font(.subheadline).lineLimit(1)
                            Spacer()
                            Text("×\(item.line.quantity)").foregroundStyle(.secondary)
                            Text((item.listing.price * Double(item.line.quantity)).usd).font(.subheadline.weight(.semibold))
                        }
                    }
                }
                .card()

                SummaryCard(subtotal: store.cartSubtotal, shipping: store.cartShipping)
            }
            .padding()
        }
        .background(Color.screenBackground)
        .navigationTitle("Checkout")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button(action: placeOrder) {
                if processing {
                    HStack(spacing: 10) {
                        ProgressView().tint(.white)
                        Text("Processing payment…")
                    }
                } else {
                    Label("Place order · \(store.cartTotal.usd)", systemImage: payment == .applePay ? "apple.logo" : "lock.fill")
                }
            }
            .buttonStyle(PrimaryButtonStyle(tint: payment == .applePay ? .black : .brand))
            // Disabled while processing so a double tap can't create a duplicate order or charge.
            .disabled(processing || store.cart.isEmpty)
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(.bar)
        }
        .fullScreenCover(isPresented: $showConfirmation, onDismiss: onFinished) {
            OrderConfirmationView(orders: placedOrders, payment: payment)
        }
    }

    private var stepHeader: some View {
        HStack(spacing: 6) {
            ForEach(["Cart", "Checkout", "Confirmation"].indices, id: \.self) { i in
                Capsule()
                    .fill(i <= 1 ? Color.brand : Color.primary.opacity(0.12))
                    .frame(height: 5)
            }
        }
        .accessibilityLabel("Step 2 of 3, checkout")
    }

    private func placeOrder() {
        processing = true
        Task {
            try? await Task.sleep(for: .seconds(1.3))
            placedOrders = store.placeOrder(payment: payment)
            processing = false
            showConfirmation = true
        }
    }
}

struct OrderConfirmationView: View {
    @Environment(MarketStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let orders: [Order]
    let payment: PaymentMethod
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            ZStack {
                Circle().fill(Color.brand.opacity(0.12)).frame(width: 170, height: 170)
                    .scaleEffect(appeared ? 1 : 0.4)
                Circle().fill(Color.brand).frame(width: 116, height: 116)
                    .scaleEffect(appeared ? 1 : 0.2)
                Image(systemName: "checkmark")
                    .font(.system(size: 54, weight: .bold))
                    .foregroundStyle(.white)
                    .symbolEffect(.bounce, value: appeared)
            }
            .animation(.spring(response: 0.55, dampingFraction: 0.6), value: appeared)

            VStack(spacing: 8) {
                Text("Order placed!")
                    .font(.system(.largeTitle, design: .serif).weight(.bold))
                Text("Paid with \(payment.rawValue). We'll email your receipt and send tracking as soon as each seller ships.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 30)
            }

            VStack(spacing: 10) {
                ForEach(orders) { order in
                    HStack {
                        Text("#\(order.number)").font(.headline.monospaced())
                        Spacer()
                        Text(store.seller(order.sellerID)?.name ?? "").foregroundStyle(.secondary)
                        Text(order.total.usd).fontWeight(.semibold)
                    }
                    .font(.subheadline)
                }
            }
            .card()
            .padding(.horizontal)

            Spacer()

            VStack(spacing: 10) {
                Button("Track my order") {
                    store.buyerTab = .orders
                    dismiss()
                }
                .buttonStyle(.primary)
                Button("Keep shopping") {
                    store.buyerTab = .home
                    dismiss()
                }
                .buttonStyle(.secondary)
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
        .background(Color.screenBackground)
        .sensoryFeedback(.success, trigger: appeared)
        .onAppear { appeared = true }
    }
}
