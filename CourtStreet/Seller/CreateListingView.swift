import SwiftUI
import PhotosUI
import UIKit

struct CreateListingView: View {
    @Environment(MarketStore.self) private var store
    var editing: Listing? = nil
    var onDone: (() -> Void)? = nil

    @State private var draft = ListingDraft()
    @State private var priceText = ""
    @State private var photoItems: [PhotosPickerItem] = []
    @State private var showCamera = false
    @State private var viewer: PhotoViewerItem?
    @State private var attemptedSubmit = false
    @State private var shake = 0
    @State private var result: ResultSheet?

    @State private var suggestion: ListingSuggestion?
    @State private var suggesting = false
    @State private var suggestionDismissed = false
    /// Title and category the shown or applied suggestion was made for. Changing either resets the assistant.
    @State private var suggestedFor: String?
    /// Price the assistant filled in, so a new suggestion can replace it (but never a price the seller typed).
    @State private var aiPrice: Double?
    @State private var resetCount = 0
    @FocusState private var focus: Field?

    enum Field { case title, description, price, stock, sku }

    struct ResultSheet: Identifiable {
        let id = UUID()
        let result: SubmissionResult
    }

    private var isBusiness: Bool { store.currentSellerKind == .business }
    private var issues: [ValidationIssue] { ListingValidator.issues(for: draft) }
    private var price: Double { draft.price ?? 0 }
    private var fee: Double { (price * MarketStore.serviceFeeRate * 100).rounded() / 100 }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
            ReadableScroll {
                VStack(alignment: .leading, spacing: 18) {
                    Color.clear.frame(height: 0).id("top")
                    if let reason = editing?.status.reason, editing?.status.isRejected == true {
                        rejectionBanner(reason)
                    }
                    photoSection
                    fieldsSection
                    aiSection
                    descriptionSection
                    priceSection
                    if isBusiness && editing == nil { desktopCard }
                    checklist
                }
                .padding()
                .animation(.smooth, value: suggestion)
                .animation(.smooth, value: attemptedSubmit)
            }
            .onChange(of: resetCount) { _, _ in
                withAnimation(.smooth) { proxy.scrollTo("top", anchor: .top) }
            }
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.screenBackground)
            .navigationTitle(editing == nil ? "Sell an item" : "Edit listing")
            .navigationBarTitleDisplayMode(editing == nil ? .large : .inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    StatusPill(text: store.currentSellerKind.title, color: .secondary)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focus = nil }
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button(action: submit) {
                    Text(editing == nil ? "Submit listing" : "Save & resubmit")
                }
                .buttonStyle(.primary)
                .modifier(Shake(animatableData: CGFloat(shake)))
                .frame(maxWidth: Layout.readable)
                .padding(.horizontal)
                .padding(.vertical, 10)
                .background(.bar)
            }
            .sheet(item: $result) { sheet in
                SubmissionResultView(result: sheet.result) {
                    result = nil
                    if case .blocked = sheet.result { return }
                    if let onDone { onDone() } else { reset() }
                } onViewListings: {
                    result = nil
                    if let onDone { onDone() } else { reset(); store.sellerTab = .listings }
                }
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
            }
            .photoViewer(item: $viewer)
            .fullScreenCover(isPresented: $showCamera) {
                CameraPicker { image in
                    if let data = image.jpegData(compressionQuality: 0.8) { addPhotos([.data(data)]) }
                }
                .ignoresSafeArea()
            }
            .onChange(of: photoItems) { _, items in
                guard !items.isEmpty else { return }
                Task {
                    var loaded: [ListingPhoto] = []
                    for item in items {
                        if let data = try? await item.loadTransferable(type: Data.self) { loaded.append(.data(data)) }
                    }
                    addPhotos(loaded)
                    photoItems = []
                }
            }
            .onChange(of: suggestionKey) { _, key in
                // A different title or category makes the old suggestion stale: clear it and offer a new one.
                guard let made = suggestedFor, made != key else { return }
                withAnimation(.smooth) {
                    suggestion = nil
                    suggestionDismissed = false
                }
                suggestedFor = nil
            }
            .onAppear {
                loadEditing()
                ListingAssistant.prewarm()
            }
            .sensoryFeedback(.error, trigger: shake)
        }
    }

    // MARK: Sections

    private func rejectionBanner(_ reason: String) -> some View {
        Label {
            VStack(alignment: .leading, spacing: 4) {
                Text("An admin asked for changes").font(.subheadline.weight(.semibold))
                Text(reason).font(.subheadline)
            }
        } icon: {
            Image(systemName: "exclamationmark.bubble.fill").foregroundStyle(.red)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var photoSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                label("Photos", required: true, issue: .photo)
                Spacer()
                Text("\(draft.photos.count) of \(ListingPhoto.maxPerListing)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Array(draft.photos.enumerated()), id: \.offset) { index, photo in
                        ProductArt(photo: photo, symbol: draft.category?.symbol ?? "photo", category: draft.category ?? .home)
                            .frame(width: 112, height: 112)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                viewer = PhotoViewerItem(photos: draft.photos,
                                                         title: draft.title.isEmpty ? "Your photos" : draft.title, start: index)
                            }
                            .accessibilityAddTraits(.isButton)
                            .accessibilityLabel("Photo \(index + 1)\(index == 0 ? ", cover" : "")")
                            .accessibilityHint("Double-tap to view full screen and zoom")
                            .overlay(alignment: .bottomLeading) {
                                if index == 0 {
                                    Text("Cover")
                                        .font(.caption2.weight(.bold))
                                        .padding(.horizontal, 6).padding(.vertical, 3)
                                        .background(.ultraThinMaterial, in: Capsule())
                                        .padding(6)
                                }
                            }
                            .overlay(alignment: .topTrailing) {
                                Button {
                                    withAnimation(.spring(duration: 0.3)) { _ = draft.photos.remove(at: index) }
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.title3)
                                        .symbolRenderingMode(.palette)
                                        .foregroundStyle(.white, .black.opacity(0.5))
                                        .frame(width: 44, height: 44)
                                        .contentShape(Circle())
                                }
                                .padding(-6)
                                .accessibilityLabel("Remove photo \(index + 1)")
                            }
                            .transition(.scale.combined(with: .opacity))
                    }
                    if draft.photos.count < ListingPhoto.maxPerListing {
                        PhotosPicker(selection: $photoItems,
                                     maxSelectionCount: ListingPhoto.maxPerListing - draft.photos.count,
                                     matching: .images) {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
                                .foregroundStyle(attemptedSubmit && issues.contains(.photo) ? Color.red : Color.secondary.opacity(0.5))
                                .overlay {
                                    VStack(spacing: 6) {
                                        Image(systemName: draft.photos.isEmpty ? "camera.fill" : "plus").font(.title2)
                                        Text(draft.photos.isEmpty ? "Add photos" : "Add more").font(.caption.weight(.semibold))
                                    }
                                    .foregroundStyle(.secondary)
                                }
                                .frame(width: 112, height: 112)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(draft.photos.isEmpty ? "Add photos" : "Add more photos")
                    }
                }
                .padding(.vertical, 6)
            }
            HStack(spacing: 8) {
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    Button { showCamera = true } label: {
                        Label("Take photo", systemImage: "camera")
                    }
                    .buttonStyle(.bordered)
                }
                PhotosPicker(selection: $photoItems,
                             maxSelectionCount: max(1, ListingPhoto.maxPerListing - draft.photos.count),
                             matching: .images) {
                    Label("Choose from library", systemImage: "photo.on.rectangle")
                }
                .buttonStyle(.bordered)
                .disabled(draft.photos.count >= ListingPhoto.maxPerListing)
                Button {
                    useDemoPhoto()
                } label: {
                    Label("Use demo photo", systemImage: "wand.and.stars")
                }
                .buttonStyle(.borderless)
                .font(.footnote.weight(.semibold))
                .disabled(draft.photos.count >= ListingPhoto.maxPerListing)
            }
            .controlSize(.small)
            Text("Add up to \(ListingPhoto.maxPerListing) photos. The first one is the cover buyers see first.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .card()
    }

    private var fieldsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                label("Product title", required: true, issue: .title)
                TextField("e.g. Canvas daypack", text: $draft.title)
                    .accessibilityLabel("Product title")
                    .focused($focus, equals: .title)
                    .submitLabel(.next)
                    .onSubmit { focus = .description }
                    .fieldStyle(error: attemptedSubmit && issues.contains(.title))
            }
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    label("Category", required: true, issue: .category)
                    Menu {
                        ForEach(Category.allCases) { c in
                            Button { draft.category = c } label: { Label(c.title, systemImage: c.symbol) }
                        }
                    } label: {
                        HStack {
                            Text(draft.category?.title ?? "Choose")
                                .foregroundStyle(draft.category == nil ? .secondary : .primary)
                            Spacer()
                            Image(systemName: "chevron.up.chevron.down").font(.caption)
                        }
                        .fieldStyle(error: attemptedSubmit && issues.contains(.category))
                    }
                    .tint(.primary)
                }
                VStack(alignment: .leading, spacing: 6) {
                    label("Condition", required: false)
                    Menu {
                        Picker("Condition", selection: $draft.condition) {
                            ForEach(Condition.allCases) { Text($0.rawValue).tag($0) }
                        }
                    } label: {
                        HStack {
                            Text(draft.condition.rawValue).foregroundStyle(.primary)
                            Spacer()
                            Image(systemName: "chevron.up.chevron.down").font(.caption)
                        }
                        .fieldStyle(error: false)
                    }
                    .tint(.primary)
                }
            }
        }
        .card()
    }

    private var suggestionKey: String {
        draft.title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() + "|" + (draft.category?.rawValue ?? "")
    }

    private var aiReady: Bool { !draft.title.trimmingCharacters(in: .whitespaces).isEmpty && draft.category != nil }

    @ViewBuilder
    private var aiSection: some View {
        if !suggestionDismissed {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("Listing assistant", systemImage: "sparkles")
                        .font(.headline)
                        .foregroundStyle(.purple)
                    Spacer()
                    ScopeBadge(scope: .v1)
                }
                if let suggestion {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(suggestion.description)
                            .font(.subheadline)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.purple.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        if let low = suggestion.low, let high = suggestion.high {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Suggested price").font(.caption).foregroundStyle(.secondary)
                                    Text("\(low.usdWhole) – \(high.usdWhole)")
                                        .font(.title3.weight(.bold))
                                }
                                Spacer()
                                Text("Based on \(suggestion.comparableCount) similar items\n\(suggestion.source)")
                                    .font(.caption)
                                    .multilineTextAlignment(.trailing)
                                    .foregroundStyle(.secondary)
                            }
                        } else {
                            Text("No similar items yet, so set your own price")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        HStack(spacing: 8) {
                            Button {
                                apply(suggestion, edit: false)
                            } label: {
                                Text("Accept").frame(minHeight: 44)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.purple)
                            Button {
                                apply(suggestion, edit: true)
                            } label: {
                                Text("Edit").frame(minHeight: 44)
                            }
                            .buttonStyle(.bordered)
                            Button {
                                self.suggestion = nil
                                suggestionDismissed = true
                                suggestedFor = suggestionKey
                            } label: {
                                Text("Ignore").frame(minHeight: 44)
                            }
                            .buttonStyle(.bordered)
                            .tint(.secondary)
                        }
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                } else {
                    Text("Get a description draft and a price range from similar items on Court Street. You can accept, edit, or ignore both.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Button(action: requestSuggestion) {
                        HStack(spacing: 8) {
                            if suggesting {
                                ProgressView()
                                Text("Looking at similar items…")
                            } else {
                                Image(systemName: "sparkles")
                                Text(aiReady ? "Suggest description & price" : "Add a title and category first")
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.purple)
                    .disabled(!aiReady || suggesting)
                }
            }
            .card()
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(LinearGradient(colors: [.purple.opacity(0.5), Color.brand.opacity(0.4)],
                                                 startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.5)
            )
        }
    }

    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                label("Description", required: true, issue: .description)
                if draft.aiAssisted {
                    Spacer()
                    StatusPill(text: "AI draft", color: .purple, symbol: "sparkles")
                }
            }
            TextField("Material, size, wear, what's included…", text: $draft.details, axis: .vertical)
                .accessibilityLabel("Description")
                .lineLimit(4...8)
                .focused($focus, equals: .description)
                .fieldStyle(error: attemptedSubmit && issues.contains(.description))
        }
        .card()
    }

    private var priceSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    label("Price (USD)", required: true, issue: .price)
                    TextField("$0.00", text: $priceText)
                        .accessibilityLabel("Price (USD)")
                        .keyboardType(.decimalPad)
                        .focused($focus, equals: .price)
                        .fieldStyle(error: attemptedSubmit && issues.contains(.price))
                        .onChange(of: priceText) { _, text in
                            draft.price = Double(text.replacingOccurrences(of: "$", with: "").replacingOccurrences(of: ",", with: ""))
                        }
                }
                if isBusiness {
                    VStack(alignment: .leading, spacing: 6) {
                        label("Stock", required: false)
                        TextField("1", value: $draft.stock, format: .number)
                            .accessibilityLabel("Stock")
                            .keyboardType(.numberPad)
                            .focused($focus, equals: .stock)
                            .fieldStyle(error: false)
                    }
                    .frame(width: 90)
                }
            }
            if isBusiness {
                VStack(alignment: .leading, spacing: 6) {
                    label("SKU (optional)", required: false)
                    TextField("NLG-DP-SND", text: $draft.sku)
                        .accessibilityLabel("SKU (optional)")
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .focused($focus, equals: .sku)
                        .fieldStyle(error: false)
                }
            }
            if price > 0 {
                VStack(spacing: 6) {
                    feeRow("Item price", price.usd)
                    feeRow("Service fee (\(Int(MarketStore.serviceFeeRate * 100))%)", "−\(fee.usd)")
                    Divider()
                    HStack {
                        Text("You earn").font(.subheadline.weight(.semibold))
                        Spacer()
                        Text((price - fee).usd).font(.headline).foregroundStyle(Color.brand)
                            .contentTransition(.numericText())
                    }
                }
                .padding(12)
                .background(Color.brand.opacity(0.07), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .transition(.opacity)
            }
        }
        .card()
        .animation(.smooth, value: price > 0)
    }

    private var desktopCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Prefer uploading on desktop?", systemImage: "desktopcomputer").font(.subheadline.weight(.semibold))
            Text("Desktop CSV import is planned for a later release. For now, create listings here on your phone.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Button("Check desktop upload status") {
                store.showToast("Desktop upload isn't in this demo", symbol: "info.circle.fill")
            }
            .font(.footnote.weight(.semibold))
        }
        .card()
    }

    private var checklist: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Automatic approval check").font(.headline)
                Spacer()
                Text(issues.isEmpty ? "Ready" : "\(ValidationIssue.allCases.count - issues.count)/\(ValidationIssue.allCases.count)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(issues.isEmpty ? Color.brand : .secondary)
                    .contentTransition(.numericText())
            }
            ForEach(ValidationIssue.allCases) { item in
                let ok = !issues.contains(item)
                Label {
                    Text(item.checkTitle)
                        .foregroundStyle(ok ? .primary : (attemptedSubmit ? Color.red : .secondary))
                } icon: {
                    Image(systemName: ok ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(ok ? Color.brand : (attemptedSubmit ? Color.red : .secondary))
                        .contentTransition(.symbolEffect(.replace))
                }
                .font(.subheadline)
            }
            Text("Listings that pass every check go live immediately. Items that may break marketplace policy go to an admin first.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 4)
        }
        .card()
        .animation(.smooth, value: issues)
    }

    // MARK: Helpers

    private func label(_ text: String, required: Bool, issue: ValidationIssue? = nil) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Text(text).font(.subheadline.weight(.semibold))
                if required { Text("*").foregroundStyle(.red).accessibilityLabel("required") }
            }
            if attemptedSubmit, let issue, issues.contains(issue) {
                Text(issue.rawValue)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
    }

    private func feeRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value).monospacedDigit()
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }

    private func requestSuggestion() {
        guard let category = draft.category else { return }
        focus = nil
        suggesting = true
        // If the form is reset, or the title, category or condition changes while the model is thinking, drop the stale result.
        let form = resetCount, title = draft.title, key = suggestionKey, condition = draft.condition
        Task {
            let s = await ListingAssistant.suggest(title: title, category: category,
                                                   condition: condition, comparables: store.activeListings)
            suggesting = false
            guard form == resetCount, title == draft.title, key == suggestionKey, condition == draft.condition else { return }
            suggestion = s
            suggestedFor = suggestionKey
        }
    }

    private func apply(_ s: ListingSuggestion, edit: Bool) {
        draft.details = s.description
        draft.aiAssisted = true
        // Without comparables there is no midpoint, so the price field stays empty for the seller.
        if let mid = s.midpoint, draft.price == nil || draft.price == aiPrice {
            draft.price = mid
            priceText = String(format: "%.2f", mid)
            aiPrice = mid
        }
        suggestion = nil
        suggestionDismissed = true
        if edit { focus = .description }
        store.showToast(edit ? "Suggestion added. Edit it below" : "Suggestion applied", symbol: "sparkles")
    }

    /// Real sample photos for "Use demo photo", so a demo listing looks like a phone photo.
    private static let demoPhotos: [Category: [String]] = [
        .apparel: ["listing-denim"], .books: ["listing-poetry"], .electronics: ["listing-headphones", "listing-headphones-2"],
        .home: ["listing-lamp"], .bags: ["listing-tote", "listing-tote-2"], .outdoor: ["listing-hammock", "listing-hammock-2"],
        .art: ["listing-planter", "listing-planter-2"], .furniture: ["listing-armchair", "listing-armchair-2"],
    ]

    @MainActor
    private func useDemoPhoto() {
        // Each tap adds the next sample photo for the category; category art once those run out.
        let names = Self.demoPhotos[draft.category ?? .bags] ?? []
        if let next = names.map(ListingPhoto.asset).first(where: { !draft.photos.contains($0) }) {
            addPhotos([next])
            return
        }
        let category = draft.category ?? .bags
        let renderer = ImageRenderer(content:
            ProductArt(photo: nil, symbol: category.symbol, category: category, cornerRadius: 0)
                .frame(width: 600, height: 600)
        )
        renderer.scale = 1
        if let data = renderer.uiImage?.jpegData(compressionQuality: 0.85) { addPhotos([.data(data)]) }
    }

    /// Appends photos up to the per-listing limit. The first photo is the cover.
    private func addPhotos(_ new: [ListingPhoto]) {
        let room = ListingPhoto.maxPerListing - draft.photos.count
        guard room > 0, !new.isEmpty else { return }
        withAnimation(.spring(duration: 0.35)) { draft.photos.append(contentsOf: new.prefix(room)) }
        draft.symbol = nil
        if new.count > room { store.showToast("Up to \(ListingPhoto.maxPerListing) photos per listing", symbol: "photo.stack") }
    }

    private func submit() {
        focus = nil
        attemptedSubmit = true
        let outcome = store.submit(draft)
        if case .blocked = outcome {
            withAnimation(.default) { shake += 1 }
        }
        result = ResultSheet(result: outcome)
    }

    private func loadEditing() {
        guard let editing, draft.editingID == nil else { return }
        draft = ListingDraft(listing: editing)
        priceText = String(format: "%.2f", editing.price)
        suggestionDismissed = true
        suggestedFor = suggestionKey
    }

    private func reset() {
        draft = ListingDraft()
        priceText = ""
        photoItems = []
        attemptedSubmit = false
        suggestion = nil
        suggestionDismissed = false
        suggestedFor = nil
        aiPrice = nil
        resetCount += 1
    }
}

private extension ValidationIssue {
    var checkTitle: String {
        switch self {
        case .photo: "At least one photo"
        case .title: "Product title"
        case .category: "Category selected"
        case .description: "Description"
        case .price: "Price above $0"
        }
    }
}

private extension View {
    func fieldStyle(error: Bool) -> some View {
        padding(.horizontal, 12)
            .padding(.vertical, 12)
            .background(Color(UIColor.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(error ? Color.red : .clear, lineWidth: 1.5))
    }
}

struct Shake: GeometryEffect {
    var animatableData: CGFloat
    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: 8 * sin(animatableData * .pi * 4), y: 0))
    }
}

struct SubmissionResultView: View {
    let result: SubmissionResult
    var onDismiss: () -> Void
    var onViewListings: () -> Void
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: symbol)
                .font(.system(size: 60))
                .foregroundStyle(tint)
                .symbolEffect(.bounce, value: appeared)
                .padding(.top, 28)
            Text(title)
                .font(.system(.title2, design: .serif).weight(.bold))
                .multilineTextAlignment(.center)
            Text(message)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal)

            if case .blocked(let issues) = result {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(issues) { issue in
                        Label(issue.rawValue, systemImage: "xmark.circle.fill")
                            .foregroundStyle(.red)
                            .font(.subheadline)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .card()
                .padding(.horizontal)
            }

            Spacer()
            VStack(spacing: 10) {
                switch result {
                case .blocked:
                    Button("Fix listing", action: onDismiss).buttonStyle(.primary)
                case .published, .needsReview:
                    Button("View my listings", action: onViewListings).buttonStyle(.primary)
                    Button("List another item", action: onDismiss).buttonStyle(.secondary)
                }
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
        .sensoryFeedback(feedback, trigger: appeared)
        .onAppear { appeared = true }
    }

    private var feedback: SensoryFeedback {
        if case .blocked = result { return .error }
        return .success
    }

    private var symbol: String {
        switch result {
        case .published(let l) where l.status == .inactive: "pause.circle.fill"
        case .published: "checkmark.seal.fill"
        case .needsReview: "hourglass.circle.fill"
        case .blocked: "exclamationmark.octagon.fill"
        }
    }

    private var tint: Color {
        switch result {
        case .published(let l) where l.status == .inactive: .gray
        case .published: .brand
        case .needsReview: .orange
        case .blocked: .red
        }
    }

    private var title: String {
        switch result {
        case .published(let l) where l.status == .inactive: "Changes saved. Still paused"
        case .published: "Approved automatically. You're live!"
        case .needsReview: "Sent to an admin for review"
        case .blocked: "Listing can't be published yet"
        }
    }

    private var message: String {
        switch result {
        case .published(let l) where l.status == .inactive: "“\(l.title)” passed every required check, but it stays paused and hidden from buyers until you reactivate it from My listings."
        case .published(let l): "“\(l.title)” passed every required check and is now visible to buyers. No manual review was needed."
        case .needsReview(_, let reason): "\(reason). An administrator will approve it or send it back with a reason."
        case .blocked: "Fix the items below and submit again. Every listing needs a photo and a description."
        }
    }
}

/// Camera capture for devices that have one; the Simulator falls back to the photo library.
struct CameraPicker: UIViewControllerRepresentable {
    var onCapture: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { parent.onCapture(image) }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
