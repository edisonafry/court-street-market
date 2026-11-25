import SwiftUI

/// Side-by-side comparison of individual and small-business sellers.
/// Opened from account sign-up and from Account → Selling.
struct SellerTypesView: View {
    /// Highlights the seller's current type, if any.
    var current: SellerKind?

    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        ReadableScroll(maxWidth: Layout.wide) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Both seller types pay the same \(Int(MarketStore.serviceFeeRate * 100))% service fee and get paid the same way. The difference is how much you sell and what tools you need.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                // Side by side on iPad and Mac, stacked on iPhone.
                let columns = sizeClass == .regular
                    ? [GridItem(.flexible(), spacing: 16, alignment: .top), GridItem(.flexible(), spacing: 16, alignment: .top)]
                    : [GridItem(.flexible(), alignment: .top)]
                LazyVGrid(columns: columns, alignment: .leading, spacing: 16) {
                    ForEach(SellerKind.allCases) { kind in
                        card(kind)
                    }
                }

                Label("Every buyer gets purchase protection: a full refund if an item arrives damaged, wrong, or not as described, no matter which type of seller sent it.",
                      systemImage: "checkmark.shield.fill")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .background(Color.screenBackground)
        .navigationTitle("Seller types")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func card(_ kind: SellerKind) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: kind.symbol)
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Color.brand.gradient, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(kind.title).font(.headline)
                    if kind == current {
                        StatusPill(text: "Your account", color: .brand)
                    }
                }
            }
            Text(kind.summary).font(.subheadline)
            Divider()
            ForEach(kind.features) { feature in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: feature.included ? "checkmark.circle.fill" : "minus.circle")
                        .foregroundStyle(feature.included ? Color.brand : .secondary)
                        .accessibilityLabel(feature.included ? "Included" : "Not included")
                    VStack(alignment: .leading, spacing: 2) {
                        Text(feature.title).font(.subheadline.weight(.semibold))
                        Text(feature.detail).font(.caption).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }
}
