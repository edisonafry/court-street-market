# AGENTS.md

Instructions for any AI coding agent working in this repo (Codex, Claude Code, or others). Read this file first, then [README.md](README.md) for the full project context: course background, requirements, open questions, data model, and the demo walkthrough.

## What this is

Court Street Market is a native SwiftUI prototype of a general online marketplace (independent sellers and small businesses across the US), built by Team 3 for AIS 2200 at Ohio University. It runs on iPhone, iPad, and Mac (Designed for iPad). Keep the wording general: nothing should imply the marketplace is limited to Athens or Ohio (only the brand name and OU-green colors remain). It modernizes Highland Software's marketplace and has four roles: buyer, individual seller, small-business seller, and admin. There is no backend. All data is sample data held in memory, and it resets on every launch.

**Deadline:** the PA4 final demo is on **December 1, 2026**. The upload is due at 2:00 PM, and Team 3 presents at 2:50 PM on Microsoft Teams (12–15 minutes plus Q&A). Stability matters more than new features from here on.

## Working rules

1. **Commit and push after every finished change, without asking.** Build first. Push only when the build succeeds, so GitHub never holds a broken or half-finished state. Push once per change, not after every file edit.
2. **Bump the prototype version on every push to `main`.** Run `scripts/bump-version.sh` (1.1 → 1.2 → 1.3 …) and include the change in the push. The version shows only in the Admin role (Account → About), from `CourtStreet/App/AppVersion.swift`. A pre-push hook blocks pushes to `main` that don't change it; install it once per clone with `cp scripts/hooks/pre-push .git/hooks/pre-push`. Pushes to `auto-improve` don't bump; when merging `auto-improve` into `main`, add a bump commit.
3. **Work directly on `main`.** Don't create feature branches unless an experiment is genuinely risky, and merge it back once it works.
4. **Never force-push**, never rewrite pushed history, and never push to any repo other than `origin` (`github.com/edisonafry/court-street-market`, private).
5. **GitHub account:** use `edisonafry` only. Never push this project from any other GitHub account.
6. **No personal emails, phone numbers, or credentials** in the repo. Refer people to Canvas or Microsoft Teams instead.
7. **Don't change git config** (user.name or user.email). Leave that to the user.
8. **Write commit messages that describe the change** in plain language, for example "Fix cart total when shipping is free".
9. **Keep the README in sync.** If a change affects a requirement's status, a demo step, a shortcut, or a known limitation, update the matching README section in the same commit.
10. **Update the Current status section at the bottom of this file** before you end a working session, so the next agent (or the other tool) can pick up where you stopped.

## Build and run

You need Xcode 26 or later (the project was built with Xcode 27.2). The app targets iOS 18 and later. The simulator it was tested on is **iPhone 18 Pro**.

Build into `build/`, which is gitignored. Building inside the repo also avoids sandbox errors from writing to `~/Library/Developer/Xcode/DerivedData`:

```bash
xcodebuild -project CourtStreet.xcodeproj -scheme CourtStreet -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -derivedDataPath build build
```

Install and launch on the booted simulator:

```bash
xcrun simctl boot "iPhone 18 Pro"
```

```bash
xcrun simctl install booted build/Build/Products/Debug-iphonesimulator/CourtStreet.app
```

```bash
xcrun simctl launch booted com.team3.courtstreet -demoRole seller -demoTab sell
```

Screenshot (wait **7–10 seconds** after launch first, because the first frame takes about 5 seconds to draw and earlier screenshots come out blank):

```bash
xcrun simctl io booted screenshot build/shot.png
```

There are no unit tests. Check changes by building, then by launching the affected screen with the demo flags below and taking a screenshot.

### Demo launch flags (Debug builds only)

They are read from UserDefaults in `MarketStore.applyDemoLaunchArguments()`:

```
-demoRole buyer|seller|admin
-demoTab  home|search|cart|orders|account        (buyer)
          overview|listings|sell|orders|account  (seller)
          overview|approvals|accounts|account    (admin)
-demoCart YES          start with two items in the cart
-demoAppearance dark   or light / system
```

## Project facts and gotchas

- **The Xcode project is hand-written** and uses a file-system-synchronized group (objectVersion 77). Any Swift file you add under `CourtStreet/` is picked up automatically, so don't edit `project.pbxproj` just to add files.
- **`Info.plist` lives in the repo root, outside `CourtStreet/`, on purpose.** Inside the synced folder it would also be copied as a resource and break the build. It only holds `CADisableMinimumFrameDurationOnPhone`, which allows 120 Hz on ProMotion. Every other plist key comes from `INFOPLIST_KEY_*` build settings (`GENERATE_INFOPLIST_FILE = YES`).
- **Bundle ID:** `com.team3.courtstreet`. **Display name:** "Court Street".
- **No third-party packages.** Stick to SwiftUI, Swift Charts, PhotosUI, and FoundationModels.
- **Swift pitfalls already hit in this codebase:**
  - Don't use tuple key paths (`\.0`, `\.week`) in Charts or `ForEach`. Use a small `Identifiable` struct instead, like `ChartPoint`, `CategorySales`, or `ScopeSection`.
  - `if let (a, b) = optionalTuple` doesn't compile. Unwrap first, then destructure.
  - Don't name a type `Bundle`, because it shadows `Foundation.Bundle`. The sample data type is called `Seed`.
- **AI listing help** (`Model/ListingAssistant.swift`) uses Apple's on-device model with `prewarm()` and a 7-second timeout, then falls back to a written template. The price range always comes from comparable listings. Don't add network calls.
- **The service fee is 8%** (`MarketStore.serviceFeeRate`) and is taken from the seller's payout. Buyers never pay a fee (memo requirement).
- **Order numbers** start at `CS-1047` (`nextOrderNumber`).
- **Shipping and tax** live in `Model/ShippingTax.swift`: `PostalAddress`, `USState` (tax rates + state centers), `ShippingService` rate tables by zone and weight, `ShippingCalculator.quote`, and `Shipment` (one per seller in the cart). `MarketStore.cartShipments` drives the cart and checkout; `Order` stores `tax`, `shippingService`, `shippingZone`, and `billablePounds`. Every `Listing` needs `weightLb` and every `Seller` needs `location` ("City, ST") and `zip`.
- **iPad and Mac layout:** use `ReadableScroll` (in `Design/Theme.swift`) instead of a plain vertical `ScrollView`; use `Layout.listingColumns` and `Layout.statColumns(sizeClass)` for grids; cap bottom action bars with `.frame(maxWidth: Layout.readable)`. Tab views use `.tabViewStyle(.sidebarAdaptable)`.
- **Simulator gotcha:** if `simctl launch` hangs or Xcode sits on "Launching", restart the simulator service: `killall -9 com.apple.CoreSimulator.CoreSimulatorService`. In Xcode 27 the simulator window is **Device Hub**, not Simulator.app. The first frame after launch can take 10–25 seconds in the simulator.
- **Prohibited terms** that send a listing to admin review are in `ListingValidator.prohibitedTerms`.
- **Colors:** OU green `#00694E` in light mode and `#2FA882` in dark mode (`Color.brand` in `Design/Theme.swift`). Use the theme helpers (`.card()`, `PrimaryButtonStyle`, `Color.brand`) rather than hard-coded colors.

## Code map

```
CourtStreet/
  App/        CourtStreetApp.swift (entry point, RootView switches on role)
  Design/     Theme.swift (colors, formatters, button styles), CSLogo.swift
  Model/      Models.swift, MarketStore.swift (all state and actions),
              ListingAssistant.swift, SampleData.swift (Seed)
  Shared/     Components.swift, WelcomeView.swift, AccountView.swift
  Buyer/      HomeView, SearchView, ProductDetailView, CartView, OrdersView
  Seller/     SellerDashboardView, CreateListingView, SellerListingsView
  Admin/      AdminViews.swift
  Assets.xcassets   AppIcon, AccentColor
Design/       cs-logo.svg, logo preview, screenshots/
```

## Current status

_Last updated: 2026-11-30._

- **Done:** every v1 flow is built and has been tested by tapping through it in the simulator. Nov 21: scope widened to a general US marketplace; live shipping (weight + zone + carrier, Standard/Express, delivery dates) and state sales tax in cart and checkout; Top categories chart replaced with labeled rows; iPad layout (sidebar, wider grids) and Mac build (Designed for iPad) verified to build; marketplace research in `docs/marketplace-research.md`. Runs on Edison's iPhone 17 Pro (signed with his Personal Team). Nov 23: ECC `swift-reviewer` pass found no crashes; fixed 7 logic bugs (cart now drops or caps items whose stock changed, editing a listing keeps its ratings and age, stale AI suggestions are discarded, assistant session access is locked, sample order history survives registering a new buyer). The Haiku improvement loop runs on `auto-improve` with an ECC review gate. Nov 24 (version 1.4): merged 23 overnight loop changes (saved items, recently viewed, label preview, iPad grids for search and saved, sold-out items ignored in cart and checkout, many 44 pt tap targets and Dynamic Type fixes) after a simulator pass of checkout, saved, recently viewed, label preview, and admin search; the seller weekly chart is sample history plus real orders so it adds up to the gross-sales tile. Version 1.5 (Nov 24, 1 PM): 5 more loop changes (VoiceOver labels, stock toast counts the cart, 44 pt controls) and the reject sheet ignores whitespace-only reasons; loop stopped for the PA4 demo freeze. Version 1.6 (Nov 24, 1:15 PM): stress-tested buyer, seller, and admin flows in the simulator; fixed the stock message when the cart hits the limit; tagged pa4-demo. Version 1.7 (Nov 24, evening, after team feedback): returns and refunds (buyer requests on a delivered order; seller refunds or declines a change of mind; damaged, wrong, or not-as-described items always get a full refund under purchase protection; refunds reverse the payout and return the fee and are excluded from seller sales); small businesses take returns for any reason within 14 days, individual sellers only for protected reasons; "Compare seller types" screen (`Shared/SellerTypesView.swift`) from sign-up and Account; admin-only version history (`Shared/VersionHistoryView.swift`, add an entry on every version bump). Sample data: CS-1029 has a pending return for the seller demo, CS-1033 is a delivered order from an individual seller. Version 1.8: listings hold `photos: [ListingPhoto]` (`.asset(name)` for bundled sample photos in `Assets.xcassets/ListingPhotos`, `.data` for seller photos; max 6, first is the cover); `ProductGallery` pages through them on the product page; photo credits are in `docs/photo-credits.md` (keep it updated when adding photos). Version 1.9: listing assistant resets on title or category change (`suggestedFor`/`aiPrice` in CreateListingView); merged loop changes (admin tiles count session orders minus refunds, listing ratings update on review, stock on inactive listings, true-median price, accessibility tap areas). Version 2.0: full-screen photo viewer with pinch/double-tap zoom (`Shared/PhotoViewer.swift`, `.photoViewer(item:)`), opened from the product page gallery, seller listing thumbnails, and Sell form photos. Version 2.1 (Nov 25): merged 29 loop changes (editing keeps a listing paused or in review and resubmitted rejections go back to review, paused listings read "Not available right now", one rating per order, a declined change of mind can be reopened as a protected return, VoiceOver and Dynamic Type fixes, admin account actions menu, no copy promising emails); checkout quantity and price keep their width when long titles wrap. Version 2.2 (Nov 30): buyer-side security pass. `PostalAddress` requires the ZIP to match the state (`USState.zipPrefixes`, so no tax or zone dodging); buyer orders are tracked by `myOrderIDs` instead of name matching; `accountStatus(email:)` blocks suspended or deactivated sign-ins and checkout (`buyerCanPurchase`); registration refuses existing emails and adds new buyers to `accounts`; `placeOrder` and `addToCart` re-check their inputs; review stars are clamped and notes capped at `maxNoteLength`. Version 2.2.1 (Nov 30): removed grade details from the README (grades are private; don't add scores or grading comments to the repo); `bump-version.sh` now accepts a patch version (2.2.1 → 2.3). Version 2.3 (Nov 30): AGENTS.md no longer names any other GitHub account. `scripts/bump-version.sh` rolls x.9 over to (x+1).0. Buyer: sign in, browse, search, cart, checkout, tracking, rating. Seller: create listing with validation, AI suggestion, auto-approve or review, listings, orders, shipping. Admin: dashboard, approvals with reject reasons, account governance. ProMotion is on, and the README is complete.
- **Not done or not verified:** the Mac build compiles and signs but hasn't been opened (launch it from Xcode with My Mac). 120 Hz can't be checked in the simulator. Research ideas tagged "V1 polish" in `docs/marketplace-research.md` are not implemented.
- **Suggested next steps:** `pa4-demo` points at the PA4 build (1.6 kept as `pa4-demo-1.6`). Reinstall on the demo iPhone and rehearse with the walkthrough in the README; in checkout, change the ZIP along with the state.
