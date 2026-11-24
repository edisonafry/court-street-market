# Improvement backlog

Small improvements for the automated loop (`/improve-loop`). The **app-auditor** agent adds items, the **app-improver** agent does one per cycle, and finished work lands on the `auto-improve` branch for review before anything is merged into `main`.

People can add items too. Use the same format and put the most valuable ones first.

## Open

- [ ] **Accessibility labels on icon-only buttons** (accessibility) — search `CourtStreet/` for `Image(systemName:` inside `Button` labels with no text. Add `.accessibilityLabel` to each. Done when: every icon-only button has a spoken label.
- [ ] **One fee name across buyer and admin screens** (copy) — `CourtStreet/Buyer/CartView.swift` (the "Marketplace fees" row, about line 126) and `CourtStreet/Admin/AdminViews.swift` (the "Commission earned" stat tile, about line 53). Rename the cart row to "Buyer fees" so it matches "No buyer fees" on the product page, and rename the admin tile to "Service fees earned" so it matches "Service fee" in the seller screens. Keep the values unchanged. Done when: the cart shows "Buyer fees $0.00", the admin dashboard shows "Service fees earned", and no screen uses "Marketplace fees" or "Commission earned".
- [ ] **Larger quantity stepper tap targets** (accessibility) — `CourtStreet/Shared/Components.swift`, the `button(_:enabled:action:)` helper inside `QuantityStepper`, which is 34 pt. Raise its frame and `contentShape` to 44 x 44 pt, and keep the capsule look by adjusting the stepper's padding so the overall width does not grow by more than 8 pt. Done when: the plus and minus targets are at least 44 pt in both the product page and the cart, and the stepper looks the same at a glance.
- [ ] **Recently viewed row on the product page** (feature) — `CourtStreet/Model/MarketStore.swift` and `CourtStreet/Buyer/ProductDetailView.swift`. In MarketStore add an in-memory `recentlyViewed: [UUID]` (most recent first, no duplicates, capped at 8, reset on launch) and a `noteViewed(_ id: UUID)` function. In ProductDetailView, call `noteViewed` from `.task` and show a "Recently viewed" row below "More like this" with the other recently viewed active listings, excluding the current one. Hide the row when it is empty. Done when: after opening three different products, the third product page shows the first two under "Recently viewed", and a relaunch clears the row.

## Done

- [x] **Purchase protection line in checkout** (feature, 2026-11-23) — `CourtStreet/Buyer/CartView.swift`. Shield row under the checkout summary card.
- [x] **Honest "Added to cart" toast** (bug, 2026-11-23) — `CourtStreet/Model/MarketStore.swift`, `CourtStreet/Buyer/ProductDetailView.swift`. `addToCart` returns false when stock capped the quantity; the product page shows "Only N available" instead.
- [x] **"More like this" on the product page** (feature, 2026-11-23) — `CourtStreet/Buyer/ProductDetailView.swift`. Row of up to 6 active same-category listings below the details.
- [x] **Shipping estimate on listing cards** (feature, 2026-11-23) — `CourtStreet/Shared/Components.swift`. "+$X shipping" under the price, from `store.shippingQuote(for:)`; hidden when there's no quote.

## Blocked
