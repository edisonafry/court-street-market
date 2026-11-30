import SwiftUI

struct CartView: View {
    @Environment(MarketStore.self) private var store
    @Namespace private var zoom
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if store.cartItems.isEmpty {
                    ContentUnavailableView {
                        Label("Your cart is empty", systemImage: "cart")
                    } description: {
                        Text("Find something you love from independent sellers.")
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

    private var cartContent: some View {
        ReadableScroll {
            VStack(spacing: 16) {
                ForEach(store.cartShipments) { shipment in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 8) {
                            SellerAvatar(seller: shipment.seller, size: 26)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(shipment.seller.name).font(.subheadline.weight(.semibold))
                                Text("Ships from \(shipment.seller.location)").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(shipment.quote.cost.usd).font(.subheadline.monospacedDigit()).foregroundStyle(.secondary)
                        }
                        ForEach(shipment.items, id: \.line.id) { item in
                            CartLineRow(listing: item.listing, quantity: item.line.quantity)
                            if item.line.id != shipment.items.last?.line.id { Divider() }
                        }
                    }
                    .card()
                }

                SummaryCard(subtotal: store.cartSubtotal, shipping: store.cartShipping,
                            tax: store.cartTax, taxState: store.shippingAddress.state,
                            note: "Estimated to \(store.deliveryArea)")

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
            .frame(maxWidth: Layout.readable)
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
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Remove \(listing.title)")
                }
            }
        }
    }
}

/// Tax wording for the cart and checkout. An empty state asks for one, a 0% state says so,
/// and any other state keeps the rate label passed in as `taxable`.
private func taxWording(for state: String, taxable: String) -> String {
    if state.isEmpty { return "Estimated tax (enter a state)" }
    if SalesTax.rate(for: state) == 0 { return "Sales tax (none in \(state))" }
    return taxable
}

struct SummaryCard: View {
    let subtotal: Double
    let shipping: Double
    var tax: Double = 0
    var taxState: String = ""
    var note: String?

    var body: some View {
        VStack(spacing: 10) {
            row("Subtotal", subtotal.usd)
            row("Shipping", shipping == 0 ? "Free" : shipping.usd)
            row(taxWording(for: taxState, taxable: "Estimated tax (\(SalesTax.label(for: taxState)))"), tax.usd)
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
                Text((subtotal + shipping + tax).usd).font(.title3.weight(.bold)).contentTransition(.numericText())
            }
            if let note {
                Text(note).font(.caption).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .animation(.smooth, value: shipping + tax)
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
        ReadableScroll {
            VStack(spacing: 16) {
                stepHeader

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label("Ship to", systemImage: "mappin.circle.fill").font(.headline)
                        Spacer()
                        Button(editingAddress ? "Done" : "Edit") {
                            withAnimation(.smooth) { editingAddress.toggle() }
                        }
                        .font(.subheadline.weight(.semibold))
                        .disabled(editingAddress && !store.shippingAddress.isComplete)
                    }
                    if editingAddress {
                        AddressForm(address: $store.shippingAddress)
                    } else {
                        Text(store.shippingAddress.formatted).foregroundStyle(.secondary)
                    }
                }
                .card()

                deliveryCard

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

                SummaryCard(subtotal: store.cartSubtotal, shipping: store.cartShipping,
                            tax: store.cartTax, taxState: store.shippingAddress.state)

                Label {
                    Text("Purchase protection: full refund if your order doesn't arrive or isn't as described.")
                } icon: {
                    Image(systemName: "shield.fill").foregroundStyle(Color.brand)
                }
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .leading)
                .card()

                Text("Sales tax is collected by the marketplace and sent to your state; it isn't a marketplace fee. Shipping is the carrier's rate for each seller's package, based on weight and distance. Distance zones are bands of distance between the seller and the buyer.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding()
        }
        .background(Color.screenBackground)
        .navigationTitle("Checkout")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                // Explains why the button is greyed out while the address editor is still open.
                if !store.buyerCanPurchase {
                    Label("Your account is \(store.accountStatus(email: store.buyerEmail).rawValue.lowercased()), so you can't place orders.",
                          systemImage: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .frame(maxWidth: .infinity)
                } else if editingAddress && store.shippingAddress.isComplete {
                    Text("Tap Done to confirm your address before you place the order.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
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
                .disabled(processing || store.cartItems.isEmpty || editingAddress || !store.shippingAddress.isComplete
                          || !store.buyerCanPurchase)
            }
            .frame(maxWidth: Layout.readable)
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(.bar)
        }
        .fullScreenCover(isPresented: $showConfirmation, onDismiss: onFinished) {
            OrderConfirmationView(orders: placedOrders, payment: payment)
        }
    }

    private var deliveryCard: some View {
        @Bindable var store = store
        return VStack(alignment: .leading, spacing: 12) {
            Label("Delivery", systemImage: "shippingbox.fill").font(.headline)
            Picker("Delivery speed", selection: $store.deliverySpeed) {
                ForEach(DeliverySpeed.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)

            ForEach(store.cartShipments) { shipment in
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(shipment.seller.name).font(.subheadline.weight(.semibold))
                            Text("\(shipment.seller.location) → \(store.shippingAddress.city), \(store.shippingAddress.state)")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(shipment.quote.cost.usd).font(.subheadline.weight(.semibold).monospacedDigit())
                            .contentTransition(.numericText())
                    }
                    ForEach(shipment.items, id: \.line.id) { item in
                        HStack(spacing: 10) {
                            ProductArt(listing: item.listing, cornerRadius: 8).frame(width: 36, height: 36)
                            Text(item.listing.title).font(.subheadline)
                            Spacer()
                            // Long titles wrap; the quantity and price keep their full width.
                            Text("×\(item.line.quantity)").foregroundStyle(.secondary).fixedSize()
                            Text((item.listing.price * Double(item.line.quantity)).usd).font(.subheadline).fixedSize()
                        }
                    }
                    HStack(spacing: 6) {
                        Image(systemName: "truck.box.fill").foregroundStyle(Color.brand)
                        Text("\(shipment.quote.service.rawValue) · \(shipment.quote.billablePounds) lb · distance zone \(shipment.quote.zone)")
                    }
                    .font(.caption)
                    Text(shipment.quote.arrivalText).font(.caption.weight(.semibold)).foregroundStyle(Color.brand)
                    if shipment.quote.service.speed != store.deliverySpeed {
                        Label("Express is only available up to 70 lb, so this package ships Standard.", systemImage: "info.circle")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(12)
                .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .card()
        .sensoryFeedback(.selection, trigger: store.deliverySpeed)
        .animation(.smooth, value: store.deliverySpeed)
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
            let placed = store.placeOrder(payment: payment)
            processing = false
            // Nothing to confirm if the cart emptied while payment was processing.
            guard !placed.isEmpty else { return }
            placedOrders = placed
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
                Text("Paid with \(payment.rawValue). Your receipt and tracking appear under Orders as each seller ships.")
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

/// Structured shipping address; shipping rates and sales tax update as the state and ZIP change.
struct AddressForm: View {
    @Binding var address: PostalAddress
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // At accessibility text sizes, stack State and ZIP vertically so the five digits are never clipped.
        let stateZipLayout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(spacing: 10))
        VStack(alignment: .leading, spacing: 10) {
            TextField("Full name", text: $address.name)
                .textContentType(.name)
            TextField("Street address", text: $address.street)
                .textContentType(.fullStreetAddress)
            TextField("City", text: $address.city)
                .textContentType(.addressCity)
            stateZipLayout {
                Picker("State", selection: $address.state) {
                    ForEach(USState.all) { Text("\($0.name) (\($0.code))").tag($0.code) }
                }
                .pickerStyle(.menu)
                .tint(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 2)
                .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
                TextField("ZIP", text: $address.zip)
                    .keyboardType(.numberPad)
                    .textContentType(.postalCode)
                    .frame(minWidth: 110)
                    .onChange(of: address.zip) { _, new in
                        let digits = String(new.filter { $0.isASCII && $0.isNumber }.prefix(5))
                        if digits != new { address.zip = digits }
                    }
            }
            if !address.isComplete {
                ForEach(address.problems, id: \.self) { problem in
                    Label(problem, systemImage: "exclamationmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            } else {
                Label("\(taxWording(for: address.state, taxable: "Tax: \(SalesTax.label(for: address.state))")) · rates update live", systemImage: "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundStyle(Color.brand)
            }
        }
        .textFieldStyle(.roundedBorder)
    }
}
