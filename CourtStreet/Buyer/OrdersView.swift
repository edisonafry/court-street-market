import SwiftUI

struct OrdersView: View {
    @Environment(MarketStore.self) private var store
    @Namespace private var zoom

    var body: some View {
        NavigationStack {
            Group {
                if store.buyerOrders.isEmpty {
                    ContentUnavailableView("No orders yet", systemImage: "shippingbox",
                                           description: Text("Orders you place will show up here with tracking."))
                } else {
                    ReadableScroll {
                        LazyVStack(spacing: 12) {
                            ForEach(store.buyerOrders) { order in
                                NavigationLink(value: OrderRoute(id: order.id)) {
                                    OrderRow(order: order, subtitle: store.seller(order.sellerID)?.name ?? "")
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                }
            }
            .background(Color.screenBackground)
            .navigationTitle("Orders")
            .marketDestinations(zoom)
        }
    }
}

struct OrderRow: View {
    let order: Order
    let subtitle: String

    var body: some View {
        HStack(spacing: 14) {
            if let first = order.lines.first {
                ProductArt(line: first, cornerRadius: 14)
                    .frame(width: 70, height: 70)
                    .overlay(alignment: .bottomTrailing) {
                        if order.lines.count > 1 {
                            Text("+\(order.lines.count - 1)")
                                .font(.caption2.weight(.bold))
                                .padding(4)
                                .background(.thinMaterial, in: Capsule())
                                .padding(4)
                        }
                    }
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("#\(order.number)").font(.subheadline.weight(.semibold).monospaced())
                    Spacer()
                    StatusPill(text: order.pillText, color: order.pillColor)
                }
                HStack(spacing: 0) {
                    Text(order.lines.first?.title ?? "").lineLimit(1)
                    if order.lines.count > 1 {
                        // The suffix keeps its width so long titles truncate before "+ N more".
                        Text(" + \(order.lines.count - 1) more").lineLimit(1).layoutPriority(1)
                    }
                }
                .font(.subheadline)
                HStack {
                    Text("\(subtitle) · \(order.placedAt.shortDate)")
                    Spacer()
                    Text(order.total.usd).fontWeight(.semibold).foregroundStyle(.primary)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
        .card(padding: 12)
    }
}

/// Shipping progress, the carrier link, and the post-delivery rating loop.
struct OrderDetailView: View {
    @Environment(MarketStore.self) private var store
    let orderID: UUID

    @State private var stars = 0
    @State private var comment = ""
    @State private var startingReturn = false
    @State private var returnReason: ReturnReason?
    @State private var returnNote = ""

    var body: some View {
        if let order = store.order(orderID) {
            ReadableScroll {
                VStack(spacing: 16) {
                    trackingCard(order)
                    if order.status == .delivered {
                        reviewCard(order)
                        returnCard(order)
                    }
                    itemsCard(order)
                    detailsCard(order)
                    demoControls(order)
                }
                .padding()
                .animation(.smooth, value: order.status)
                .animation(.smooth, value: order.returnRequest)
                .animation(.smooth, value: startingReturn)
            }
            .background(Color.screenBackground)
            .navigationTitle("Order #\(order.number)")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func trackingCard(_ order: Order) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(order.status.title).font(.title3.weight(.bold))
                    Text(statusLine(order)).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: order.status.symbol)
                    .font(.title)
                    .foregroundStyle(order.status.color)
                    .symbolEffect(.bounce, value: order.status)
            }

            VStack(alignment: .leading, spacing: 0) {
                ForEach(OrderStatus.allCases) { step in
                    let done = step <= order.status
                    HStack(alignment: .top, spacing: 12) {
                        VStack(spacing: 0) {
                            Circle()
                                .fill(done ? Color.brand : Color.primary.opacity(0.15))
                                .frame(width: 18, height: 18)
                                .overlay {
                                    if done {
                                        Image(systemName: "checkmark").font(.system(size: 9, weight: .heavy)).foregroundStyle(.white)
                                    }
                                }
                            if step != .delivered {
                                Rectangle()
                                    .fill(step < order.status ? Color.brand : Color.primary.opacity(0.15))
                                    .frame(width: 3, height: 30)
                            }
                        }
                        Text(step.title)
                            .font(.subheadline.weight(done ? .semibold : .regular))
                            .foregroundStyle(done ? .primary : .secondary)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityValue(done ? "Complete" : "Not yet")
                }
            }

            if let carrier = order.carrier, let tracking = order.trackingNumber {
                Divider()
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(carrier.rawValue).font(.subheadline.weight(.semibold))
                        Text(tracking).font(.caption.monospaced()).foregroundStyle(.secondary).textSelection(.enabled)
                    }
                    Spacer()
                    if let url = carrier.trackingURL(tracking) {
                        Link(destination: url) {
                            Label("Carrier site", systemImage: "arrow.up.right.square")
                                .font(.subheadline.weight(.semibold))
                        }
                    }
                }
            }
        }
        .card()
    }

    private func statusLine(_ order: Order) -> String {
        switch order.status {
        case .placed: "Waiting for the seller to ship"
        case .shipped: "On its way · Arrives in 2–3 days"
        case .outForDelivery: "Arriving today"
        case .delivered: "Delivered to \(order.address.split(separator: "\n").dropFirst().first ?? "your address")"
        }
    }

    @ViewBuilder
    private func reviewCard(_ order: Order) -> some View {
        let sellerName = store.seller(order.sellerID)?.name ?? "the seller"
        VStack(alignment: .leading, spacing: 12) {
            if let review = order.review {
                Label("Thanks for rating \(sellerName)!", systemImage: "heart.fill")
                    .font(.headline)
                    .foregroundStyle(Color.brand)
                starRow(value: review.stars, interactive: false)
                if !review.comment.isEmpty { Text("“\(review.comment)”").font(.subheadline).italic() }
            } else {
                Text("How was your experience with \(sellerName)?").font(.headline)
                starRow(value: stars, interactive: true)
                TextField("Add a comment (optional)", text: $comment, axis: .vertical)
                    .lineLimit(2...4)
                    .textFieldStyle(.roundedBorder)
                Button("Submit rating") {
                    store.submitReview(orderID: order.id, stars: stars, comment: comment)
                    store.showToast("Rating submitted", symbol: "star.fill")
                }
                .buttonStyle(.primary)
                .disabled(stars == 0)
            }
        }
        .card()
        .transition(.scale(scale: 0.95).combined(with: .opacity))
    }

    private func starRow(value: Int, interactive: Bool) -> some View {
        HStack(spacing: interactive ? 0 : 8) {
            ForEach(1...5, id: \.self) { i in
                let star = Image(systemName: i <= value ? "star.fill" : "star")
                    .font(.title2)
                    .foregroundStyle(.orange)
                    .symbolEffect(.bounce, value: value == i)
                if interactive {
                    // 44 x 44 pt tap target per star; VoiceOver reads the chosen star as selected.
                    Button { stars = i } label: {
                        star
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(i) star\(i == 1 ? "" : "s")")
                    .accessibilityAddTraits(i == value ? .isSelected : [])
                } else {
                    star
                        .accessibilityLabel("\(i) star\(i == 1 ? "" : "s")")
                }
            }
        }
        .sensoryFeedback(.selection, trigger: stars)
    }

    private func itemsCard(_ order: Order) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Items").font(.headline)
            ForEach(order.lines) { line in
                HStack(spacing: 12) {
                    ProductArt(line: line).frame(width: 54, height: 54)
                    VStack(alignment: .leading) {
                        Text(line.title).font(.subheadline.weight(.semibold))
                        Text("Qty \(line.quantity)").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(line.total.usd).font(.subheadline)
                }
            }
            Divider()
            HStack { Text("Subtotal"); Spacer(); Text(order.subtotal.usd) }.font(.subheadline)
            HStack {
                Text(order.shippingService.map { "Shipping (\($0.rawValue))" } ?? "Shipping")
                Spacer()
                Text(order.shipping.usd)
            }
            .font(.subheadline)
            if order.tax > 0 {
                HStack { Text("Sales tax"); Spacer(); Text(order.tax.usd) }.font(.subheadline)
            }
            HStack { Text("Total").font(.headline); Spacer(); Text(order.total.usd).font(.headline) }
            if let refunded = order.refundedAmount {
                HStack { Text("Refunded"); Spacer(); Text("−\(refunded.usd)") }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.brand)
            }
        }
        .card()
    }

    // MARK: Returns

    /// Request a return on a delivered order, then follow it to a refund or a decline.
    @ViewBuilder
    private func returnCard(_ order: Order) -> some View {
        let seller = store.seller(order.sellerID)
        let sellerName = seller?.name ?? "The seller"
        // A declined return with a reopen window shows the reason picker instead of the declined card.
        if let request = order.returnRequest, !(startingReturn && order.canRequestReturn) {
            VStack(alignment: .leading, spacing: 8) {
                switch request.status {
                case .requested:
                    Label("Return requested", systemImage: "arrow.uturn.backward.circle.fill")
                        .font(.headline)
                        .foregroundStyle(.orange)
                    Text("\(request.reason.rawValue). Waiting for \(sellerName) to respond.")
                        .font(.subheadline)
                    Text("You'll get \(order.refundAmount(for: request.reason).usd) back to your \(order.payment.rawValue). "
                         + (request.reason.isProtected ? "A free return label is included."
                                                       : "You pay to send the item back."))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                case .refunded(let amount, let date):
                    Label("Refunded \(amount.usd)", systemImage: "checkmark.circle.fill")
                        .font(.headline)
                        .foregroundStyle(Color.brand)
                    Text("Sent to your \(order.payment.rawValue) on \(date.shortDate). It can take 3 to 5 business days to show up.")
                        .font(.subheadline)
                case .declined(let reason):
                    Label("Return declined", systemImage: "xmark.circle.fill")
                        .font(.headline)
                        .foregroundStyle(.red)
                    Text("\(sellerName): “\(reason)”").font(.subheadline)
                    Text("If the item arrived damaged, wrong, or not as described, purchase protection still covers you.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if order.canRequestReturn {
                        Button("Request a protected return") {
                            startingReturn = true
                        }
                        .buttonStyle(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .card()
        } else if order.canRequestReturn {
            // After a decline, the picker only offers protected reasons, so change of mind is never offered again.
            let reopening = order.isDeclined
            let anyReason = (seller?.kind.acceptsAnyReturn ?? false) && !reopening
            let reasons = ReturnReason.allCases.filter { $0.isProtected || anyReason }
            VStack(alignment: .leading, spacing: 12) {
                if startingReturn {
                    Text(reopening ? "Request a protected return" : "Return or refund").font(.headline)
                    Text(reopening
                         ? "Purchase protection covers items that arrived damaged, wrong, or not as described, until \(order.returnDeadline.shortDate)."
                         : anyReason
                         ? "\(sellerName) takes returns for any reason until \(order.returnDeadline.shortDate)."
                         : "\(sellerName) is an individual seller, so returns are for items that arrived damaged, wrong, or not as described.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    VStack(spacing: 0) {
                        ForEach(reasons) { reason in
                            Button { returnReason = reason } label: {
                                HStack {
                                    Image(systemName: returnReason == reason ? "largecircle.fill.circle" : "circle")
                                        .foregroundStyle(Color.brand)
                                    Text(reason.rawValue).foregroundStyle(.primary)
                                    Spacer()
                                }
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(returnReason == reason ? .isSelected : [])
                        }
                    }
                    TextField("What happened? (optional)", text: $returnNote, axis: .vertical)
                        .lineLimit(2...4)
                        .textFieldStyle(.roundedBorder)
                    if let reason = returnReason {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("Refund to \(order.payment.rawValue)")
                                Spacer()
                                Text(order.refundAmount(for: reason).usd).fontWeight(.semibold)
                            }
                            .font(.subheadline)
                            Text(reason.isProtected
                                 ? "Full refund, including shipping. A free return label is included."
                                 : "Items and tax refunded. Original shipping isn't refunded, and you pay to send it back.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    Button("Request return") {
                        if let reason = returnReason {
                            store.requestReturn(orderID: order.id, reason: reason, note: returnNote)
                            store.showToast("Return requested. \(sellerName) sees it under Orders.", symbol: "arrow.uturn.backward.circle.fill")
                        }
                        startingReturn = false
                        returnReason = nil
                        returnNote = ""
                    }
                    .buttonStyle(.primary)
                    .disabled(returnReason == nil)
                    Button("Cancel") {
                        startingReturn = false
                        returnReason = nil
                    }
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 44)
                } else {
                    Button {
                        startingReturn = true
                    } label: {
                        Label("Return or refund", systemImage: "arrow.uturn.backward")
                    }
                    .buttonStyle(.secondary)
                    Text("Return by \(order.returnDeadline.shortDate) · \(seller?.kind.returnPolicy ?? "")")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .card()
        }
    }

    private func detailsCard(_ order: Order) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(order.payment.rawValue, systemImage: order.payment.symbol)
            Label(order.address.replacingOccurrences(of: "\n", with: ", "), systemImage: "mappin.and.ellipse")
            Label("Placed \(order.placedAt.formatted(date: .abbreviated, time: .shortened))", systemImage: "calendar")
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    @ViewBuilder
    private func demoControls(_ order: Order) -> some View {
        if let next = order.status.next {
            Button {
                store.advance(order.id)
            } label: {
                Label("Demo: move to “\(next.title)”", systemImage: "forward.fill")
                    .font(.footnote.weight(.semibold))
                    .frame(minHeight: 44)
            }
            .buttonStyle(.bordered)
            .tint(.secondary)
        }
    }
}
