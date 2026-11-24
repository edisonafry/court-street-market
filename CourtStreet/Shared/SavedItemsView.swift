import SwiftUI

extension MarketStore {
    /// Hearted listings that are still active, in the same order as the marketplace.
    var savedListings: [Listing] {
        activeListings.filter { saved.contains($0.id) }
    }
}

/// Account > Saved items: every listing the buyer has hearted.
struct SavedItemsView: View {
    @Environment(MarketStore.self) private var store

    var body: some View {
        Group {
            if store.savedListings.isEmpty {
                ContentUnavailableView("No saved items", systemImage: "heart")
            } else {
                ReadableScroll {
                    LazyVStack(spacing: 12) {
                        ForEach(store.savedListings) { listing in
                            ListingRow(listing: listing)
                        }
                    }
                    .padding()
                }
            }
        }
        .background(Color.screenBackground)
        .navigationTitle("Saved items")
    }
}
