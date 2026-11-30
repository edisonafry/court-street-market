import SwiftUI

struct WelcomeView: View {
    @Environment(MarketStore.self) private var store
    @State private var email = ""
    @State private var password = ""
    @State private var errors: [String] = []
    @State private var showRegister = false
    @State private var resetSent = false
    @State private var appeared = false
    @FocusState private var focus: Field?

    enum Field { case email, password }

    var body: some View {
        ZStack {
            background
            ReadableScroll(maxWidth: 520) {
                VStack(spacing: 28) {
                    Spacer(minLength: 40)
                    VStack(spacing: 14) {
                        CSLogo(size: 104)
                            .shadow(color: .black.opacity(0.3), radius: 20, y: 10)
                            .scaleEffect(appeared ? 1 : 0.6)
                            .opacity(appeared ? 1 : 0)
                        Text("Court Street Market")
                            .font(.largeTitle.weight(.bold))
                            .fontDesign(.serif)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.white)
                        Text("Buy and sell with independent sellers, anywhere")
                            .font(.body)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    .offset(y: appeared ? 0 : 20)

                    VStack(spacing: 14) {
                        field("Email", text: $email, field: .email, secure: false)
                        field("Password", text: $password, field: .password, secure: true)

                        if !errors.isEmpty {
                            VStack(alignment: .leading, spacing: 4) {
                                ForEach(errors, id: \.self) { error in
                                    Label(error, systemImage: "exclamationmark.circle.fill")
                                }
                            }
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .transition(.opacity)
                        }

                        Button("Sign in", action: signIn)
                            .buttonStyle(.primary)

                        HStack {
                            Button("Forgot password?") {
                                if email.isEmpty { errors = ["Enter your email to reset your password"] } else { resetSent = true }
                            }
                            Spacer()
                            Button("Create account") { showRegister = true }
                                .fontWeight(.semibold)
                        }
                        .font(.subheadline)
                    }
                    .padding(20)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 40)

                    VStack(spacing: 10) {
                        Text("DEMO: CONTINUE AS")
                            .font(.caption.weight(.bold))
                            .kerning(1.2)
                            .foregroundStyle(.white.opacity(0.7))
                        HStack(spacing: 10) {
                            ForEach(Role.allCases) { role in
                                Button {
                                    store.signIn(as: role)
                                } label: {
                                    VStack(spacing: 6) {
                                        Image(systemName: role.symbol).font(.title3)
                                        Text(role.title).font(.subheadline.weight(.semibold))
                                    }
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity, minHeight: 72)
                                    .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(.white.opacity(0.25)))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .opacity(appeared ? 1 : 0)
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 30)
                .animation(.smooth, value: errors)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.1)) { appeared = true }
        }
        .sheet(isPresented: $showRegister) { RegisterView() }
        .alert("Check your email", isPresented: $resetSent) {
            Button("OK") {}
        } message: {
            Text("We sent a password reset link to \(email).")
        }
    }

    private var background: some View {
        ZStack {
            LinearGradient(colors: [Color.ouGreen, Color.ouGreenDeep], startPoint: .top, endPoint: .bottom)
            BrickPattern()
                .opacity(0.07)
        }
        .ignoresSafeArea()
    }

    @ViewBuilder
    private func field(_ title: String, text: Binding<String>, field: Field, secure: Bool) -> some View {
        Group {
            if secure {
                SecureField(title, text: text)
                    .textContentType(.password)
            } else {
                TextField(title, text: text)
                    .keyboardType(.emailAddress)
                    .textContentType(.username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
        }
        .focused($focus, equals: field)
        .submitLabel(field == .email ? .next : .go)
        .onSubmit { if field == .email { focus = .password } else { signIn() } }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .frame(minHeight: 50)
        .background(Color(UIColor.systemBackground).opacity(0.85), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func signIn() {
        var problems: [String] = []
        if email.trimmingCharacters(in: .whitespaces).isEmpty { problems.append("Email is required") }
        else if !email.contains("@") || !email.contains(".") { problems.append("Email must be a valid address") }
        if password.isEmpty { problems.append("Password is required") }
        // An admin-suspended or deactivated account can't sign in.
        if problems.isEmpty {
            switch store.accountStatus(email: email) {
            case .active: break
            case .suspended: problems.append("This account is suspended. Contact support to restore it.")
            case .deactivated: problems.append("This account has been deactivated.")
            }
        }
        errors = problems
        guard problems.isEmpty else { return }
        focus = nil
        store.signIn(as: .buyer)
    }
}

/// Faint brick texture for the welcome background.
struct BrickPattern: View {
    var body: some View {
        Canvas { context, size in
            let brick = CGSize(width: 64, height: 26)
            let gap: CGFloat = 6
            var y: CGFloat = 0
            var row = 0
            while y < size.height {
                var x: CGFloat = row.isMultiple(of: 2) ? 0 : -(brick.width + gap) / 2
                while x < size.width {
                    let rect = CGRect(x: x, y: y, width: brick.width, height: brick.height)
                    context.fill(Path(roundedRect: rect, cornerRadius: 4), with: .color(.white))
                    x += brick.width + gap
                }
                y += brick.height + gap
                row += 1
            }
        }
    }
}

struct RegisterView: View {
    @Environment(MarketStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    enum AccountType: String, CaseIterable, Identifiable {
        case buyer = "Buyer", individual = "Individual seller", business = "Small business"
        var id: Self { self }
        var symbol: String {
            switch self {
            case .buyer: "bag.fill"
            case .individual: "person.fill"
            case .business: "storefront.fill"
            }
        }
    }

    @State private var type: AccountType = .buyer
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var businessName = ""
    @State private var errors: [String: String] = [:]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("I want to", selection: $type) {
                        ForEach(AccountType.allCases) { t in
                            Label(t.rawValue, systemImage: t.symbol).tag(t)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                } header: {
                    Text("Account type")
                } footer: {
                    Text("No username needed, and no admin approval to start buying.")
                }

                Section("Your details") {
                    validated("Full name", text: $name, key: "name")
                    validated("Email", text: $email, key: "email")
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                    VStack(alignment: .leading, spacing: 4) {
                        SecureField("Password (8+ characters)", text: $password)
                        if let e = errors["password"] { Text(e).font(.caption).foregroundStyle(.red) }
                    }
                    if type == .business {
                        validated("Business name", text: $businessName, key: "business")
                    }
                }

                if type != .buyer {
                    Section {
                        let kind: SellerKind = type == .business ? .business : .individual
                        VStack(alignment: .leading, spacing: 4) {
                            Text(kind.summary).font(.subheadline)
                            Text("Returns: \(kind.returnPolicy.lowercased(with: nil)).")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        NavigationLink {
                            SellerTypesView(current: kind)
                        } label: {
                            Label("Compare seller types", systemImage: "rectangle.split.2x1")
                        }
                        Label("Identity and payout details are checked automatically. Valid applications are approved right away.",
                              systemImage: "bolt.badge.checkmark")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Create account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Create", action: create).fontWeight(.semibold) }
            }
            .animation(.smooth, value: type)
            .animation(.smooth, value: errors)
        }
    }

    private func validated(_ title: String, text: Binding<String>, key: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            TextField(title, text: text)
            if let e = errors[key] { Text(e).font(.caption).foregroundStyle(.red) }
        }
    }

    private func create() {
        var e: [String: String] = [:]
        if name.trimmingCharacters(in: .whitespaces).isEmpty { e["name"] = "Full name is required" }
        if email.trimmingCharacters(in: .whitespaces).isEmpty { e["email"] = "Email is required" }
        else if !email.contains("@") || !email.contains(".") { e["email"] = "Enter a valid email address" }
        // Registering with someone else's email would take over their account.
        else if store.emailInUse(email) { e["email"] = "An account with this email already exists. Sign in instead." }
        if password.count < 8 { e["password"] = "Password must be at least 8 characters" }
        if type == .business && businessName.trimmingCharacters(in: .whitespaces).isEmpty {
            e["business"] = "Business name is required"
        }
        errors = e
        guard e.isEmpty else { return }

        if type == .buyer {
            store.buyerName = name
            store.buyerEmail = email
            // Listed in Admin → Accounts so the new buyer can be reviewed or suspended like any other.
            store.accounts.insert(UserAccount(name: name, email: email, type: "Buyer", joined: Date(), orders: 0, reports: 0), at: 0)
        } else {
            store.currentSellerKind = type == .business ? .business : .individual
        }
        dismiss()
        store.signIn(as: type == .buyer ? .buyer : .seller)
        store.showToast("Welcome to Court Street, \(name.split(separator: " ").first.map(String.init) ?? name)!",
                        symbol: "hand.wave.fill")
    }
}
