import SwiftUI
import UIKit

/// Product imagery: the listing's cover photo, or category art when it has none.
struct ProductArt: View {
    var photo: ListingPhoto?
    var symbol: String
    var category: Category
    var cornerRadius: CGFloat = 16

    init(listing: Listing, cornerRadius: CGFloat = 16) {
        photo = listing.photos.first
        symbol = listing.symbol
        category = listing.category
        self.cornerRadius = cornerRadius
    }

    init(line: OrderLine, cornerRadius: CGFloat = 12) {
        photo = line.photo
        symbol = line.symbol
        category = line.category
        self.cornerRadius = cornerRadius
    }

    init(photo: ListingPhoto?, symbol: String, category: Category, cornerRadius: CGFloat = 16) {
        self.photo = photo
        self.symbol = symbol
        self.category = category
        self.cornerRadius = cornerRadius
    }

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            ZStack {
                if let image = photo?.image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    LinearGradient(colors: category.gradient, startPoint: .topLeading, endPoint: .bottomTrailing)
                    Circle()
                        .fill(.white.opacity(0.16))
                        .frame(width: geo.size.width * 0.95)
                        .offset(x: -geo.size.width * 0.32, y: -geo.size.height * 0.38)
                        .blur(radius: side * 0.08)
                    Image(systemName: symbol)
                        .font(.system(size: side * 0.4, weight: .regular))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.22), radius: side * 0.06, y: side * 0.04)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Swipeable photos for the product page, with a "2 of 3" count. Tap a photo to open it full screen and zoom.
/// A listing with no photos shows category art.
struct ProductGallery: View {
    let listing: Listing
    @State private var current: Int? = 0
    @State private var viewer: PhotoViewerItem?

    private var page: Int { current ?? 0 }

    var body: some View {
        Group {
            if listing.photos.count > 1 {
                // A paging scroll view instead of a page-style TabView, which doesn't swipe reliably
                // inside the product page's stretchy header.
                ScrollView(.horizontal) {
                    LazyHStack(spacing: 0) {
                        ForEach(Array(listing.photos.enumerated()), id: \.offset) { index, photo in
                            ProductArt(photo: photo, symbol: listing.symbol, category: listing.category, cornerRadius: 0)
                                .containerRelativeFrame(.horizontal)
                                .id(index)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.paging)
                .scrollIndicators(.hidden)
                .scrollPosition(id: $current)
                .overlay(alignment: .bottomTrailing) {
                    Text("\(page + 1) of \(listing.photos.count)")
                        .font(.caption.weight(.semibold).monospacedDigit())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(.trailing, 14)
                        .padding(.bottom, 40)
                        .accessibilityHidden(true)
                }
            } else {
                ProductArt(listing: listing, cornerRadius: 0)
            }
        }
        .overlay(alignment: .bottomLeading) {
            if !listing.photos.isEmpty {
                Label("Tap to zoom", systemImage: "arrow.up.left.and.arrow.down.right")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.leading, 14)
                    .padding(.bottom, 40)
                    .accessibilityHidden(true)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            guard !listing.photos.isEmpty else { return }
            viewer = PhotoViewerItem(photos: listing.photos, title: listing.title, start: page)
        }
        .accessibilityElement()
        .accessibilityLabel(listing.photos.isEmpty ? "No photo"
                            : "Photo \(page + 1) of \(listing.photos.count)")
        .accessibilityHint(listing.photos.isEmpty ? "" : "Double-tap to view full screen and zoom")
        .accessibilityAddTraits(listing.photos.isEmpty ? .isImage : [.isImage, .isButton])
        .photoViewer(item: $viewer)
    }
}

struct SellerAvatar: View {
    let seller: Seller
    var size: CGFloat = 44

    var body: some View {
        Group {
            if let logo = seller.logo, let image = UIImage(data: logo) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    seller.monogramColor
                    Text(seller.initials)
                        .font(.system(size: size * 0.38, weight: .bold, design: .serif))
                        .foregroundStyle(.white)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.28, style: .continuous))
        .accessibilityHidden(true)
    }
}

struct StatusPill: View {
    let text: String
    let color: Color
    var symbol: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            if let symbol { Image(systemName: symbol) }
            Text(text)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(color)
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(color.opacity(0.14), in: Capsule())
    }
}

struct RatingLabel: View {
    let rating: Double
    let count: Int

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "star.fill").foregroundStyle(.orange)
            Text(rating, format: .number.precision(.fractionLength(1)))
                .fontWeight(.semibold)
            Text("(\(count))").foregroundStyle(.secondary)
        }
        .font(.subheadline)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rated \(rating.formatted(.number.precision(.fractionLength(1)))) out of 5, \(count) \(count == 1 ? "review" : "reviews")")
    }
}

struct SectionHeader: View {
    let title: String
    var action: String? = nil
    var perform: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(.title3.weight(.bold))
            Spacer()
            if let action, let perform {
                Button(action, action: perform)
                    .font(.subheadline.weight(.semibold))
            }
        }
    }
}

struct StatTile: View {
    let title: String
    let value: String
    var symbol: String
    var tint: Color = .brand

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 30, height: 30)
                .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            Text(value)
                .font(.title2.weight(.bold))
                .contentTransition(.numericText())
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(title)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: 14)
        .accessibilityElement(children: .combine)
    }
}

struct QuantityStepper: View {
    @Binding var value: Int
    var range: ClosedRange<Int>

    var body: some View {
        HStack(spacing: 0) {
            button("minus", label: "Decrease quantity", enabled: value > range.lowerBound) { value -= 1 }
            Text("\(value)")
                .font(.headline.monospacedDigit())
                .frame(minWidth: 26)
                .contentTransition(.numericText())
            button("plus", label: "Increase quantity", enabled: value < range.upperBound) { value += 1 }
        }
        .padding(.horizontal, 2)
        .background(Color.primary.opacity(0.06), in: Capsule())
        .animation(.snappy, value: value)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Quantity")
        .accessibilityValue("\(value)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: if value < range.upperBound { value += 1 }
            case .decrement: if value > range.lowerBound { value -= 1 }
            @unknown default: break
            }
        }
    }

    private func button(_ symbol: String, label: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.bold))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.35)
        .accessibilityLabel(label)
    }
}

/// A full-width search field that looks like the PA3 mockup's.
struct SearchFieldButton: View {
    var placeholder = "Search products or sellers…"
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                Text(placeholder)
                Spacer()
            }
            .font(.body)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(minHeight: 48)
            .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color.hairline.opacity(0.6)))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Search products or sellers")
    }
}

struct ChipButton: View {
    let title: String
    var symbol: String? = nil
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let symbol { Image(systemName: symbol) }
                Text(title)
            }
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 14)
            .frame(minHeight: 36)
            .padding(.vertical, 4)
            .foregroundStyle(selected ? .white : .primary)
            .background(selected ? Color.brand : Color.cardBackground, in: Capsule())
            .overlay(Capsule().strokeBorder(selected ? .clear : Color.hairline.opacity(0.6)))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// V1 / Deferred scope badge used to answer "is this in Version 1?" on screen.
struct ScopeBadge: View {
    enum Scope { case v1, deferred, pending }
    let scope: Scope

    var body: some View {
        switch scope {
        case .v1: StatusPill(text: "Version 1", color: .brand)
        case .deferred: StatusPill(text: "Deferred · V2", color: .gray)
        case .pending: StatusPill(text: "Pending stakeholder", color: .orange)
        }
    }
}

struct ToastOverlay: View {
    @Environment(MarketStore.self) private var store

    var body: some View {
        ZStack {
            if let toast = store.toast {
                HStack(spacing: 10) {
                    Image(systemName: toast.symbol).foregroundStyle(Color.brand)
                    Text(toast.message).font(.subheadline.weight(.semibold))
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(.regularMaterial, in: Capsule())
                .shadow(color: .black.opacity(0.15), radius: 16, y: 6)
                .padding(.top, 6)
                .transition(.move(edge: .top).combined(with: .opacity))
                .id(toast.id)
                .task(id: toast.id) {
                    try? await Task.sleep(for: .seconds(2.2))
                    if store.toast?.id == toast.id { store.toast = nil }
                }
            }
        }
        .animation(.spring(duration: 0.4), value: store.toast)
        .sensoryFeedback(.success, trigger: store.toast?.id)
    }
}

// MARK: - Shared navigation destinations

extension EnvironmentValues {
    @Entry var zoomNamespace: Namespace.ID? = nil
}

extension View {
    @ViewBuilder
    func zoomSource(id: some Hashable, in namespace: Namespace.ID?) -> some View {
        if let namespace { matchedTransitionSource(id: id, in: namespace) } else { self }
    }
}

/// Registered once at the root of each NavigationStack; nested screens inherit the zoom namespace.
struct MarketDestinations: ViewModifier {
    var zoom: Namespace.ID

    func body(content: Content) -> some View {
        content
            .environment(\.zoomNamespace, zoom)
            .navigationDestination(for: ListingRoute.self) { route in
                ProductDetailView(listingID: route.id)
                    .navigationTransition(.zoom(sourceID: route.id, in: zoom))
                    .environment(\.zoomNamespace, zoom)
            }
            .navigationDestination(for: SellerRoute.self) { route in
                StorefrontView(sellerID: route.id)
                    .environment(\.zoomNamespace, zoom)
            }
            .navigationDestination(for: CollectionRoute.self) { route in
                CollectionView(collectionID: route.id)
                    .navigationTransition(.zoom(sourceID: route.id, in: zoom))
                    .environment(\.zoomNamespace, zoom)
            }
            .navigationDestination(for: OrderRoute.self) { route in
                OrderDetailView(orderID: route.id)
                    .environment(\.zoomNamespace, zoom)
            }
    }
}

extension View {
    func marketDestinations(_ zoom: Namespace.ID) -> some View { modifier(MarketDestinations(zoom: zoom)) }
}

// MARK: - Listing cards

struct ListingCard: View {
    @Environment(MarketStore.self) private var store
    @Environment(\.zoomNamespace) private var zoom
    let listing: Listing
    var width: CGFloat? = nil

    var body: some View {
        NavigationLink(value: ListingRoute(id: listing.id)) {
            VStack(alignment: .leading, spacing: 8) {
                ProductArt(listing: listing)
                    .aspectRatio(1, contentMode: .fit)
                    .overlay(alignment: .topTrailing) { saveButton }
                    .overlay(alignment: .bottomLeading) {
                        if listing.stock == 0 {
                            StatusPill(text: "Sold out", color: .white)
                                .background(.black.opacity(0.35), in: Capsule())
                                .padding(8)
                        }
                    }
                    .zoomSource(id: listing.id, in: zoom)
                VStack(alignment: .leading, spacing: 2) {
                    Text(listing.title)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(2, reservesSpace: true)
                    Text(store.seller(listing.sellerID)?.name ?? "")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    Text(listing.price.usd)
                        .font(.subheadline.weight(.bold))
                        .padding(.top, 2)
                    if let quote = store.shippingQuote(for: listing) {
                        Text("+\(quote.cost.usd) shipping")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            .frame(width: width)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(listing.title), \(listing.price.usd)\(isSaved ? ", saved" : "")")
        .accessibilityAction(named: isSaved ? "Remove from saved" : "Save") {
            store.toggleSaved(listing.id)
        }
    }

    private var isSaved: Bool { store.saved.contains(listing.id) }

    private var saveButton: some View {
        let saved = store.saved.contains(listing.id)
        return Button {
            store.toggleSaved(listing.id)
        } label: {
            Image(systemName: saved ? "heart.fill" : "heart")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(saved ? .red : .white)
                .frame(width: 34, height: 34)
                .background(.black.opacity(0.22), in: Circle())
                .contentTransition(.symbolEffect(.replace))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(3)
        .sensoryFeedback(.impact(weight: .light), trigger: saved)
        .accessibilityLabel(saved ? "Remove from saved" : "Save")
    }
}

struct ListingRow: View {
    @Environment(MarketStore.self) private var store
    @Environment(\.zoomNamespace) private var zoom
    let listing: Listing

    var body: some View {
        NavigationLink(value: ListingRoute(id: listing.id)) {
            HStack(spacing: 14) {
                ProductArt(listing: listing, cornerRadius: 14)
                    .frame(width: 92, height: 92)
                    .zoomSource(id: listing.id, in: zoom)
                VStack(alignment: .leading, spacing: 4) {
                    Text(listing.title).font(.headline).lineLimit(2)
                    Text("\(store.seller(listing.sellerID)?.name ?? "") · \(listing.condition.rawValue)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    HStack {
                        Text(listing.price.usd).font(.headline)
                        Spacer()
                        if listing.reviewCount > 0 {
                            RatingLabel(rating: listing.rating, count: listing.reviewCount).font(.caption)
                        }
                    }
                }
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .card(padding: 10)
        }
        .buttonStyle(.plain)
    }
}
