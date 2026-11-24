# Improvement backlog

Small improvements for the automated loop (`/improve-loop`). The **app-auditor** agent adds items, the **app-improver** agent does one per cycle, and finished work lands on the `auto-improve` branch for review before anything is merged into `main`.

People can add items too. Use the same format and put the most valuable ones first.

## Open

- [ ] **Recently viewed row on the product page** (feature) — `CourtStreet/Model/MarketStore.swift` and `CourtStreet/Buyer/ProductDetailView.swift`. In MarketStore add an in-memory `recentlyViewed: [UUID]` (most recent first, no duplicates, capped at 8, reset on launch) and a `noteViewed(_ id: UUID)` function. In ProductDetailView, call `noteViewed` from `.task` and show a "Recently viewed" row below "More like this" with the other recently viewed active listings, excluding the current one. Hide the row when it is empty. Done when: after opening three different products, the third product page shows the first two under "Recently viewed", and a relaunch clears the row.

- [ ] **Saved items screen** (feature) — `CourtStreet/Shared/AccountView.swift` and a new file `CourtStreet/Shared/SavedItemsView.swift`. Hearts write to `store.saved`, but nothing lists saved items. Add a "Saved items" section at the top of the account List with a NavigationLink and a count. `SavedItemsView` shows `store.activeListings` whose ids are in `store.saved`, using `ListingRow`, inside `ReadableScroll`, with `ContentUnavailableView("No saved items", systemImage: "heart")` when empty. `ListingRow` pushes `ListingRoute`, so the account stack needs `MarketDestinations` (`Shared/Components.swift`, around line 312) if it doesn't already have it. Done when: saving two products from a listing card and a product page shows both under Account > Saved items, and removing them shows the empty state.
- [ ] **Explain the Express fallback in the cart** (bug) — `CourtStreet/Buyer/CartView.swift`, `deliveryCard` (around line 271). When the Express picker is selected and a seller's package is over 70 lb, `ShippingCalculator.quote` in `CourtStreet/Model/ShippingTax.swift` (around line 217) silently ships by UPS Ground, so the card still reads Express. Keep the quote math as it is. Under that seller's shipment row, add a caption when `shipment.quote.service.speed != store.deliverySpeed`: "Express is only available up to 70 lb, so this package ships Standard." Done when: with Express selected and a package over 70 lb, that seller shows the caption and a Standard carrier; with Standard selected, or with a light package, no caption appears.
- [ ] **Bigger tap targets on the listing-card heart and cart trash button** (accessibility) — `CourtStreet/Shared/Components.swift` (`saveButton` in the listing card, a 34 pt heart) and `CourtStreet/Buyer/CartView.swift` (the `Image(systemName: "trash")` remove button, around line 101). Give each control a hit area of at least 44 x 44 pt with `.frame(width: 44, height: 44)` and `.contentShape(Rectangle())` on the label. Keep the visible 34 pt heart circle the same size. Done when: tapping the corners of a 44 pt square around the heart saves the listing, and the trash button's hit area is at least 44 pt, so a tap just beside the glyph removes the item.

## Done

- [x] **Purchase protection line in checkout** (feature, 2026-11-23) — `CourtStreet/Buyer/CartView.swift`. Shield row under the checkout summary card.
- [x] **Honest "Added to cart" toast** (bug, 2026-11-23) — `CourtStreet/Model/MarketStore.swift`, `CourtStreet/Buyer/ProductDetailView.swift`. `addToCart` returns false when stock capped the quantity; the product page shows "Only N available" instead.
- [x] **"More like this" on the product page** (feature, 2026-11-23) — `CourtStreet/Buyer/ProductDetailView.swift`. Row of up to 6 active same-category listings below the details.
- [x] **Shipping estimate on listing cards** (feature, 2026-11-23) — `CourtStreet/Shared/Components.swift`. "+$X shipping" under the price, from `store.shippingQuote(for:)`; hidden when there's no quote.
- [x] **Accessibility labels on icon-only buttons** (accessibility, 2026-11-23) — `CourtStreet/Buyer/ProductDetailView.swift`, `CourtStreet/Shared/Components.swift`. Share button and quantity stepper buttons now have spoken labels.
- [x] **One fee name across buyer and admin screens** (copy, 2026-11-23) — `CourtStreet/Buyer/CartView.swift`, `CourtStreet/Admin/AdminViews.swift`. Cart row now "Buyer fees"; admin tile now "Service fees earned".
- [x] **Larger quantity stepper tap targets** (accessibility, 2026-11-23) — `CourtStreet/Shared/Components.swift`. Plus and minus are now 44 x 44 pt; the stepper is about 8 pt wider.

## Blocked
