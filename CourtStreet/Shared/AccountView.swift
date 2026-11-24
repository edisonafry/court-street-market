import SwiftUI
import PhotosUI

struct AccountView: View {
    @Environment(MarketStore.self) private var store
    @AppStorage("appearance") private var appearance: Appearance = .system
    @State private var logoItem: PhotosPickerItem?
    @Namespace private var zoom

    var body: some View {
        @Bindable var store = store
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        SavedItemsView()
                    } label: {
                        LabeledContent {
                            Text("\(store.savedListings.count)")
                        } label: {
                            Label("Saved items", systemImage: "heart")
                        }
                    }
                }

                Section {
                    HStack(spacing: 14) {
                        profileImage
                        VStack(alignment: .leading, spacing: 3) {
                            Text(profileName).font(.title3.weight(.bold))
                            Text(profileEmail).font(.subheadline).foregroundStyle(.secondary)
                            StatusPill(text: store.role == .seller ? store.currentSellerKind.title : store.role.title,
                                       color: .brand, symbol: store.role.symbol)
                                .padding(.top, 2)
                        }
                    }
                    .padding(.vertical, 6)
                }

                Section {
                    Picker("Viewing as", selection: $store.role) {
                        ForEach(Role.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                } header: {
                    Text("Demo role")
                } footer: {
                    Text("Switch between the buyer, seller, and administrator experiences without signing out.")
                }

                if store.role == .seller {
                    Section {
                        Picker("Seller type", selection: $store.currentSellerKind) {
                            ForEach(SellerKind.allCases) { Text($0.title).tag($0) }
                        }
                        NavigationLink {
                            SellerTypesView(current: store.currentSellerKind)
                        } label: {
                            Label("Compare seller types", systemImage: "rectangle.split.2x1")
                        }
                        if store.currentSellerKind == .business {
                            PhotosPicker(selection: $logoItem, matching: .images) {
                                HStack {
                                    Label("Storefront logo", systemImage: "photo.badge.plus")
                                    Spacer()
                                    SellerAvatar(seller: store.currentSeller, size: 32)
                                }
                            }
                            if store.currentSeller.logo != nil {
                                Button("Remove logo", role: .destructive) { store.setStorefrontLogo(nil) }
                            }
                        }
                    } header: {
                        Text("Selling")
                    } footer: {
                        Text(store.currentSellerKind == .business
                             ? "Small businesses get inventory tracking, SKUs, catalog import, and a branded storefront."
                             : "Individual sellers get the fastest path: photo, title, price, done.")
                    }
                }

                Section("Display") {
                    Picker("Appearance", selection: $appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    }
                }

                Section("Security") {
                    LabeledContent("Sign-in", value: "Email and password")
                    HStack {
                        Text("Two-factor authentication")
                        Spacer()
                        ScopeBadge(scope: .pending)
                    }
                }

                Section {
                    NavigationLink {
                        ScopeView()
                    } label: {
                        Label("Version 1 scope", systemImage: "list.bullet.clipboard")
                    }
                    // Version is for the team's admin demo only; buyers and sellers don't see it.
                    if store.role == .admin {
                        LabeledContent("Prototype", value: "Version \(AppVersion.prototype)")
                    }
                } header: {
                    Text("About")
                } footer: {
                    Text("AIS 2200 · Team 3 · Sample data resets when the app restarts.")
                }

                Section {
                    Button("Sign out", role: .destructive) { store.signOut() }
                }
            }
            .navigationTitle("Account")
            .marketDestinations(zoom)
            .onChange(of: logoItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self) {
                        store.setStorefrontLogo(data)
                        store.showToast("Storefront logo updated", symbol: "photo.fill")
                    }
                }
            }
        }
    }

    private var profileName: String {
        switch store.role {
        case .buyer: store.buyerName
        case .seller: store.currentSeller.name
        case .admin: "Marketplace Admin"
        }
    }

    private var profileEmail: String {
        switch store.role {
        case .buyer: store.buyerEmail
        case .seller: "hello@northline.example"
        case .admin: "admin@courtstreet.example"
        }
    }

    @ViewBuilder
    private var profileImage: some View {
        switch store.role {
        case .seller:
            SellerAvatar(seller: store.currentSeller, size: 60)
        case .admin:
            CSLogo(size: 60)
        case .buyer:
            Text(store.buyerName.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined())
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 60, height: 60)
                .background(Color.brand.gradient, in: Circle())
        }
    }
}

/// Every feature with its Version 1 or deferred status.
struct ScopeView: View {
    @Environment(MarketStore.self) private var store

    private struct Item: Identifiable {
        let id = UUID()
        let name: String
        let scope: ScopeBadge.Scope
    }

    private struct ScopeSection: Identifiable {
        let title: String
        let items: [Item]
        var id: String { title }
        init(_ title: String, _ items: [Item]) {
            self.title = title
            self.items = items
        }
    }

    private let sections: [ScopeSection] = [
        ScopeSection("All users", [
            Item(name: "Self-registration without a username", scope: .v1),
            Item(name: "Sign in, sign out, password reset", scope: .v1),
            Item(name: "Light and dark mode", scope: .v1),
            Item(name: "Two-factor authentication", scope: .pending),
            Item(name: "Buyer–seller messaging", scope: .pending),
            Item(name: "Multi-language support", scope: .deferred),
        ]),
        ScopeSection("Buyers", [
            Item(name: "Search and browse across all sellers", scope: .v1),
            Item(name: "Unified checkout: card, Apple Pay, PayPal", scope: .v1),
            Item(name: "No buyer fees", scope: .v1),
            Item(name: "Order history and shipping tracking", scope: .v1),
            Item(name: "Star rating and comment after delivery", scope: .v1),
            Item(name: "Return or refund request after delivery", scope: .v1),
            Item(name: "Purchase protection on every order", scope: .v1),
            Item(name: "Recommended items and notifications", scope: .deferred),
        ]),
        ScopeSection("Sellers", [
            Item(name: "List from a phone photo", scope: .v1),
            Item(name: "Photo and description required", scope: .v1),
            Item(name: "Automatic approval when valid", scope: .v1),
            Item(name: "AI description and price suggestions", scope: .v1),
            Item(name: "Fee shown before and after a sale", scope: .v1),
            Item(name: "Shipping labels or own tracking", scope: .v1),
            Item(name: "Inventory, SKUs, storefront logo (business)", scope: .v1),
            Item(name: "Individual vs. small-business comparison", scope: .v1),
            Item(name: "Refund or decline return requests", scope: .v1),
            Item(name: "Storefront colors, fonts, images", scope: .deferred),
            Item(name: "Seller analytics beyond the dashboard", scope: .deferred),
        ]),
        ScopeSection("Administrators", [
            Item(name: "Automatic vendor onboarding", scope: .v1),
            Item(name: "Exception review queue with reasons", scope: .v1),
            Item(name: "Account search, suspend, deactivate", scope: .v1),
            Item(name: "Marketplace dashboard (actual results)", scope: .v1),
            Item(name: "AI-generated business summaries", scope: .deferred),
            Item(name: "Fraud and bot detection", scope: .deferred),
        ]),
    ]

    var body: some View {
        List {
            // Version history is for the team's admin demo only, like the version number.
            if store.role == .admin {
                Section {
                    NavigationLink {
                        VersionHistoryView()
                    } label: {
                        LabeledContent {
                            Text("1.0 – \(AppVersion.prototype)")
                        } label: {
                            Label("Version history", systemImage: "clock.arrow.circlepath")
                        }
                    }
                } footer: {
                    Text("What went into each prototype update.")
                }
            }
            ForEach(sections) { section in
                Section(section.title) {
                    ForEach(section.items) { item in
                        HStack {
                            Text(item.name).font(.subheadline)
                            Spacer(minLength: 12)
                            ScopeBadge(scope: item.scope)
                        }
                    }
                }
            }
        }
        .navigationTitle("Version 1 scope")
        .navigationBarTitleDisplayMode(.inline)
    }
}
