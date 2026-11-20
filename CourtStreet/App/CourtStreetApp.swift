import SwiftUI

@main
struct CourtStreetApp: App {
    @State private var store = MarketStore()
    @AppStorage("appearance") private var appearance: Appearance = .system

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .tint(.brand)
                .preferredColorScheme(appearance.colorScheme)
        }
    }
}

struct RootView: View {
    @Environment(MarketStore.self) private var store

    var body: some View {
        ZStack {
            if !store.isSignedIn {
                WelcomeView()
                    .transition(.opacity.combined(with: .scale(scale: 1.04)))
            } else {
                switch store.role {
                case .buyer: BuyerTabs().transition(.opacity)
                case .seller: SellerTabs().transition(.opacity)
                case .admin: AdminTabs().transition(.opacity)
                }
            }
        }
        .animation(.smooth(duration: 0.35), value: store.role)
        .animation(.smooth(duration: 0.45), value: store.isSignedIn)
        .overlay(alignment: .top) { ToastOverlay() }
    }
}

enum Appearance: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: Self { self }
    var title: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
