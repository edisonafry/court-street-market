import SwiftUI
import UIKit

extension Color {
    /// OU green #00694E, lifted in dark mode so text and buttons keep contrast.
    static let brand = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.184, green: 0.659, blue: 0.510, alpha: 1)
            : UIColor(red: 0.000, green: 0.412, blue: 0.306, alpha: 1)
    })
    static let ouGreen = Color(hex: 0x00694E)
    static let ouGreenDeep = Color(hex: 0x00402F)
    static let cardBackground = Color(UIColor.secondarySystemGroupedBackground)
    static let screenBackground = Color(UIColor.systemGroupedBackground)
    static let hairline = Color(UIColor.separator)

    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

extension Double {
    var usd: String { formatted(.currency(code: "USD")) }
    var usdWhole: String { formatted(.currency(code: "USD").precision(.fractionLength(0))) }
}

extension Date {
    static func daysAgo(_ days: Double) -> Date { Date().addingTimeInterval(-days * 86_400) }
    var shortDate: String { formatted(.dateTime.month(.abbreviated).day()) }
}

struct ChartPoint: Identifiable {
    let label: String
    let value: Double
    var id: String { label }
    init(_ label: String, _ value: Double) {
        self.label = label
        self.value = value
    }
}

// MARK: - Buttons

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    var tint: Color = .brand

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isEnabled ? tint : Color.gray.opacity(0.45))
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.snappy(duration: 0.18), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    var tint: Color = .primary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(tint)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.25), lineWidth: 1.2)
            )
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.snappy(duration: 0.18), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var secondary: SecondaryButtonStyle { SecondaryButtonStyle() }
}

// MARK: - Cards

struct CardModifier: ViewModifier {
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

extension View {
    func card(padding: CGFloat = 16) -> some View { modifier(CardModifier(padding: padding)) }
}

// MARK: - iPad and Mac layout

/// A vertical ScrollView that keeps its content at a comfortable width on iPad and Mac.
/// On iPhone the content is narrower than `maxWidth`, so nothing changes there.
struct ReadableScroll<Content: View>: View {
    var maxWidth: CGFloat = Layout.readable
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            content
                .frame(maxWidth: maxWidth)
                .frame(maxWidth: .infinity)
        }
    }
}

enum Layout {
    /// Forms, checkout, detail screens.
    static let readable: CGFloat = 720
    /// Browsing grids and dashboards.
    static let wide: CGFloat = 1180

    /// Listing grid: two columns on iPhone, more as the screen widens.
    static let listingColumns = [GridItem(.adaptive(minimum: 160, maximum: 260), spacing: 14)]
    /// Stat tiles: two across on iPhone, four across on iPad and Mac so the row always fills.
    static func statColumns(_ sizeClass: UserInterfaceSizeClass?) -> [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 12), count: sizeClass == .regular ? 4 : 2)
    }
}
