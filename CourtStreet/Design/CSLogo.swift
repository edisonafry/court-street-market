import SwiftUI

/// Placeholder "CS" mark: white serif monogram over brick rows (Court Street's brick pavement).
struct CSLogo: View {
    var size: CGFloat = 40

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.223, style: .continuous)
                .fill(Color.ouGreen)
            RoundedRectangle(cornerRadius: size * 0.172, style: .continuous)
                .strokeBorder(.white.opacity(0.85), lineWidth: max(1, size * 0.016))
                .padding(size * 0.0625)
            VStack(spacing: size * 0.05) {
                Text("CS")
                    .font(.system(size: size * 0.42, weight: .bold, design: .serif))
                    .kerning(-size * 0.012)
                    .foregroundStyle(.white)
                BrickRows()
                    .frame(width: size * 0.547, height: size * 0.121)
            }
            .offset(y: size * 0.03)
        }
        .frame(width: size, height: size)
        .accessibilityElement()
        .accessibilityLabel("Court Street Market")
    }
}

private struct BrickRows: View {
    private let top: [CGFloat] = [170, 188, 170]
    private let bottom: [CGFloat] = [76, 188, 172, 76]

    var body: some View {
        GeometryReader { geo in
            let unit = geo.size.width / 560
            let rowHeight = geo.size.height * 0.435
            VStack(spacing: geo.size.height * 0.13) {
                row(top, unit: unit, height: rowHeight)
                row(bottom, unit: unit, height: rowHeight)
            }
        }
    }

    private func row(_ widths: [CGFloat], unit: CGFloat, height: CGFloat) -> some View {
        HStack(spacing: 16 * unit) {
            ForEach(widths.indices, id: \.self) { i in
                RoundedRectangle(cornerRadius: 10 * unit, style: .continuous)
                    .fill(.white.opacity(0.28))
                    .frame(width: widths[i] * unit, height: height)
            }
        }
    }
}

struct CSWordmark: View {
    var logoSize: CGFloat = 34
    var subtitle: String? = nil

    var body: some View {
        HStack(spacing: 10) {
            CSLogo(size: logoSize)
            VStack(alignment: .leading, spacing: 1) {
                Text("Court Street Market")
                    .font(.system(size: logoSize * 0.5, weight: .bold, design: .serif))
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        CSLogo(size: 120)
        CSWordmark(subtitle: "Athens, Ohio")
    }
}
