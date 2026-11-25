import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

struct ListingSuggestion: Equatable {
    var description: String
    /// Nil when there are no comparable listings, so the UI asks the seller to set their own price.
    var low: Double?
    var high: Double?
    var comparableCount: Int
    var source: String

    var midpoint: Double? {
        guard let low, let high else { return nil }
        return ((low + high) / 2).rounded()
    }
}

/// V1 listing assistance: a description draft plus a price range from comparable listings.
/// Uses Apple's on-device model when available, otherwise a template.
enum ListingAssistant {
    private static let instructions = """
        You write short, honest listing descriptions for an online marketplace of independent sellers. \
        Two sentences, under 45 words. No emojis, no prices, no invented brand names or measurements.
        """
    /// Prewarmed session, set on the main actor and taken by the model call off it, so access is locked.
    private static var warmSession: Any?
    private static let warmLock = NSLock()

    private static func takeWarmSession() -> Any? {
        warmLock.lock(); defer { warmLock.unlock() }
        let s = warmSession
        warmSession = nil
        return s
    }

    /// Loads the on-device model ahead of time so the first suggestion is fast.
    static func prewarm() {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *), case .available = SystemLanguageModel.default.availability {
            warmLock.lock(); defer { warmLock.unlock() }
            guard warmSession == nil else { return }
            let session = LanguageModelSession(instructions: instructions)
            session.prewarm()
            warmSession = session
        }
        #endif
    }

    static func suggest(title: String, category: Category, condition: Condition, comparables: [Listing]) async -> ListingSuggestion {
        let range = priceRange(category: category, condition: condition, comparables: comparables)
        let low = range?.0, high = range?.1, count = range?.2 ?? 0

        // Cap the wait so a slow model never stalls a live demo; the template is the fallback.
        let started = Date()
        let aiText = await firstResult(within: 7) {
            await onDeviceDescription(title: title, category: category, condition: condition)
        }
        if let text = aiText {
            return ListingSuggestion(description: text, low: low, high: high, comparableCount: count, source: "On-device AI")
        }

        // A brief pause so an instant template still reads as "thinking", but never after a timeout.
        let waited = Date().timeIntervalSince(started)
        if waited < 0.9 { try? await Task.sleep(for: .seconds(0.9 - waited)) }
        return ListingSuggestion(
            description: templateDescription(title: title, category: category, condition: condition),
            low: low, high: high, comparableCount: count, source: "Market trends"
        )
    }

    /// Returns nil when there are no comparable listings; no fallback range is invented.
    static func priceRange(category: Category, condition: Condition, comparables: [Listing]) -> (Double, Double, Int)? {
        let prices = comparables.filter { $0.category == category }.map(\.price).sorted()
        guard !prices.isEmpty else { return nil }
        let mid = prices.count / 2
        // An even count has two middle prices; the median is their average.
        let middle = prices.count % 2 == 0 ? (prices[mid - 1] + prices[mid]) / 2 : prices[mid]
        let median = middle * condition.priceFactor
        let low = max(1, (median * 0.85).rounded())
        let high = max(low + 2, (median * 1.15).rounded())
        // The count is the number of active same-category listings, the same ones the median uses.
        return (low, high, prices.count)
    }

    private static func onDeviceDescription(title: String, category: Category, condition: Condition) async -> String? {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            guard case .available = SystemLanguageModel.default.availability else { return nil }
            let session = (takeWarmSession() as? LanguageModelSession) ?? LanguageModelSession(instructions: instructions)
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
        case .home: detail = "A simple upgrade for any room."
        case .bags: detail = "Sturdy straps, working zippers, and plenty of room."
        case .outdoor: detail = "Ready to ride or pack for the weekend."
        case .art: detail = "Handmade, so small variations make each one unique."
        case .furniture: detail = "Solid and stable; packed carefully for shipping."
        }
        return "\(state). \(detail) Ships within 2 business days."
    }
}
