# Improvement backlog

Small improvements for the automated loop (`/improve-loop`). The **app-auditor** agent adds items, the **app-improver** agent does one per cycle, and finished work lands on the `auto-improve` branch for review before anything is merged into `main`.

People can add items too. Use the same format and put the most valuable ones first.

## Open


- [ ] **Search results as a grid on iPad** (iPad layout) — `CourtStreet/Buyer/SearchView.swift`, the results `LazyVStack` (around line 96). Read `@Environment(\.horizontalSizeClass)`. On a regular width, show results in `LazyVGrid(columns: Layout.listingColumns, spacing: 18)` using `ListingCard`, the same as the Home grid. Keep the `ListingRow` list on iPhone. Done when: on iPad or a regular-width Mac window, a search such as "bag" shows several listing cards per row, and on iPhone the rows look the same as before.
- [ ] **Clearer tax wording in the cart and checkout** (copy) — `CourtStreet/Buyer/CartView.swift`, the tax row in `SummaryCard` (around line 126) and the checkout "Tax:" line (around line 454). Today a 0% state reads "Estimated tax (No sales tax)", and an empty state reads the same way, which sounds like a fact before any state is entered. Change the wording at these two call sites: with a 0% state, show "Sales tax (none in OR)" using the state code; when the state field is empty, show "Estimated tax (enter a state)". Keep the current output for states with a rate above 0. Done when: choosing a 0% state such as OR shows "Sales tax (none in OR)" in the summary, and clearing the state shows "Estimated tax (enter a state)".
- [ ] **Bigger star-rating targets with a selected state** (accessibility) — `CourtStreet/Buyer/OrdersView.swift`, `starRow(value:interactive:)` (around line 199). Each star is a 22 pt glyph with `onTapGesture`, so the tap area is well under 44 pt, and VoiceOver doesn't say which star is selected. For interactive rows only, give each star a Button with a 44 x 44 pt frame and `.contentShape(Rectangle())`, and add `.isSelected` to the star where `i == value`. Read-only stars stay as they are. Done when: each star in the rating form is at least 44 x 44 pt, and VoiceOver reads the chosen star as selected.
- [ ] **Name the listing form fields for VoiceOver** (accessibility) — `CourtStreet/Seller/CreateListingView.swift`, the `TextField`s at about lines 204, 343, 356, 367 and 378. Each has a visible `label(...)` above it, but no accessibility label, so VoiceOver reads only the placeholder ("e.g. Canvas daypack", "$0.00", "1", "NLG-DP-SND"). Add `.accessibilityLabel` to each with the visible text: "Product title", "Description", "Price (USD)", "Stock", "SKU (optional)". Done when: VoiceOver on the Create listing screen announces "Price (USD), text field" for the price field instead of the placeholder.

## Done

- [x] **Purchase protection line in checkout** (feature, 2026-11-23) — `CourtStreet/Buyer/CartView.swift`. Shield row under the checkout summary card.
- [x] **Honest "Added to cart" toast** (bug, 2026-11-23) — `CourtStreet/Model/MarketStore.swift`, `CourtStreet/Buyer/ProductDetailView.swift`. `addToCart` returns false when stock capped the quantity; the product page shows "Only N available" instead.
- [x] **"More like this" on the product page** (feature, 2026-11-23) — `CourtStreet/Buyer/ProductDetailView.swift`. Row of up to 6 active same-category listings below the details.
- [x] **Shipping estimate on listing cards** (feature, 2026-11-23) — `CourtStreet/Shared/Components.swift`. "+$X shipping" under the price, from `store.shippingQuote(for:)`; hidden when there's no quote.
- [x] **Accessibility labels on icon-only buttons** (accessibility, 2026-11-23) — `CourtStreet/Buyer/ProductDetailView.swift`, `CourtStreet/Shared/Components.swift`. Share button and quantity stepper buttons now have spoken labels.
- [x] **One fee name across buyer and admin screens** (copy, 2026-11-23) — `CourtStreet/Buyer/CartView.swift`, `CourtStreet/Admin/AdminViews.swift`. Cart row now "Buyer fees"; admin tile now "Service fees earned".
- [x] **Larger quantity stepper tap targets** (accessibility, 2026-11-23) — `CourtStreet/Shared/Components.swift`. Plus and minus are now 44 x 44 pt; the stepper is about 8 pt wider.
- [x] **Recently viewed row on the product page** (feature, 2026-11-23) — `CourtStreet/Model/MarketStore.swift`, `CourtStreet/Buyer/ProductDetailView.swift`. In-memory list of recently opened products, shown below "More like this".
- [x] **Saved items screen** (feature, 2026-11-24) — `CourtStreet/Shared/AccountView.swift`, `CourtStreet/Shared/SavedItemsView.swift`. Account row lists hearted active listings, with an empty state.
- [x] **Explain the Express fallback in the cart** (bug, 2026-11-24) — `CourtStreet/Buyer/CartView.swift`. Seller rows show a caption when Express was chosen but the package ships Standard.
- [x] **Bigger tap targets on the listing-card heart and cart trash button** (accessibility, 2026-11-24) — `CourtStreet/Shared/Components.swift`, `CourtStreet/Buyer/CartView.swift`. Heart and trash hit areas are now 44 x 44 pt.
- [x] **Honest price suggestion when there are no comparables** (bug, 2026-11-24) — `CourtStreet/Model/ListingAssistant.swift`, `CourtStreet/Seller/CreateListingView.swift`. No fixed $15 to $30 range; the card says to set your own price, and Accept fills only the description.
- [x] **Printable label preview before buying a label** (feature, 2026-11-24) — `CourtStreet/Seller/SellerListingsView.swift`. Display-only shipping label card shown when "Buy a label" is selected.

## Blocked
