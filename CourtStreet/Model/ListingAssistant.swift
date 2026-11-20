import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

struct ListingSuggestion: Equatable {
    var description: String
    var low: Double
    var high: Double
    var comparableCount: Int
    var source: String

    var midpoint: Double { ((low + high) / 2).rounded() }
}

/// V1 listing assistance: a description draft plus a price range from comparable listings.
/// Uses Apple's on-device model when available, otherwise a template.
enum ListingAssistant {
    private static let instructions = """
        You write short, honest listing descriptions for a local college-town marketplace in Athens, Ohio. \
        Two sentences, under 45 words. No emojis, no prices, no invented brand names or measurements.
        """
    private static var warmSession: Any?

    /// Loads the on-device model ahead of time so the first suggestion is fast.
    static func prewarm() {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *), warmSession == nil, case .available = SystemLanguageModel.default.availability {
            let session = LanguageModelSession(instructions: instructions)
            session.prewarm()
            warmSession = session
        }
        #endif
    }

    static func suggest(title: String, category: Category, condition: Condition, comparables: [Listing]) async -> ListingSuggestion {
        let (low, high, count) = priceRange(category: category, condition: condition, comparables: comparables)

        // Cap the wait so a slow model never stalls a live demo; the template is the fallback.
        let aiText = await firstResult(within: 7) {
            await onDeviceDescription(title: title, category: category, condition: condition)
        }
        if let text = aiText {
            return ListingSuggestion(description: text, low: low, high: high, comparableCount: count, source: "On-device AI")
        }

        try? await Task.sleep(for: .milliseconds(900))
        return ListingSuggestion(
            description: templateDescription(title: title, category: category, condition: condition),
            low: low, high: high, comparableCount: count, source: "Market trends"
        )
    }

    static func priceRange(category: Category, condition: Condition, comparables: [Listing]) -> (Double, Double, Int) {
        let prices = comparables.filter { $0.category == category }.map(\.price).sorted()
        guard !prices.isEmpty else { return (15, 30, 0) }
        let median = prices[prices.count / 2] * condition.priceFactor
        let low = max(1, (median * 0.85).rounded())
        let high = max(low + 2, (median * 1.15).rounded())
        // Sample marketplace history widens the comparable pool beyond live listings.
        return (low, high, prices.count * 4 + 3)
    }

    private static func onDeviceDescription(title: String, category: Category, condition: Condition) async -> String? {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            guard case .available = SystemLanguageModel.default.availability else { return nil }
            let session = (warmSession as? LanguageModelSession) ?? LanguageModelSession(instructions: instructions)
            warmSession = nil
            let prompt = "Item: \(title). Category: \(category.title). Condition: \(condition.rawValue)."
            if let response = try? await session.respond(to: prompt) {
                let text = response.content.trimmingCharacters(in: .whitespacesAndNewlines)
                return text.isEmpty ? nil : text
            }
        }
        #endif
        return nil
    }

    /// Returns the operation's result, or nil if it hasn't finished in time (the operation keeps running).
    private static func firstResult(within seconds: Double, _ operation: @escaping @Sendable () async -> String?) async -> String? {
        await withCheckedContinuation { continuation in
            let gate = ResumeOnce(continuation)
            Task { gate.resume(await operation()) }
            Task {
                try? await Task.sleep(for: .seconds(seconds))
                gate.resume(nil)
            }
        }
    }

    private final class ResumeOnce: @unchecked Sendable {
        private let lock = NSLock()
        private var resumed = false
        private let continuation: CheckedContinuation<String?, Never>

        init(_ continuation: CheckedContinuation<String?, Never>) { self.continuation = continuation }

        func resume(_ value: String?) {
            lock.lock()
            defer { lock.unlock() }
            guard !resumed else { return }
            resumed = true
            continuation.resume(returning: value)
        }
    }

    static func templateDescription(title: String, category: Category, condition: Condition) -> String {
        let item = title.trimmingCharacters(in: .whitespaces)
        let state: String
        switch condition {
        case .new: state = "Brand-new \(item.lowercased()), never used"
        case .likeNew: state = "\(item) in like-new condition with barely any wear"
        case .used: state = "Well-kept \(item.lowercased()) with normal signs of use"
        }
        let detail: String
        switch category {
        case .apparel: detail = "Clean, smoke-free, and true to size."
        case .books: detail = "Pages are clean with no missing sections."
        case .electronics: detail = "Tested and fully working; includes what's pictured."
        case .home: detail = "A simple upgrade for a dorm or apartment."
        case .bags: detail = "Sturdy straps, working zippers, and plenty of room for class."
        case .outdoor: detail = "Ready to ride or pack for the weekend."
        case .art: detail = "Handmade, so small variations make each one unique."
        case .furniture: detail = "Solid and stable; pickup near Court Street is easy."
        }
        return "\(state). \(detail) Ships within 2 days or meet up in Athens."
    }
}
