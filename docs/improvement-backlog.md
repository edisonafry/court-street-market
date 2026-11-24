# Improvement backlog

Small improvements for the automated loop (`/improve-loop`). The **app-auditor** agent adds items, the **app-improver** agent does one per cycle, and finished work lands on the `auto-improve` branch for review before anything is merged into `main`.

People can add items too. Use the same format and put the most valuable ones first.

## Open

- [ ] **Larger quantity stepper tap targets** (accessibility) — `CourtStreet/Shared/Components.swift`, the `button(_:enabled:action:)` helper inside `QuantityStepper`, which is 34 pt. Raise its frame and `contentShape` to 44 x 44 pt, and keep the capsule look by adjusting the stepper's padding so the overall width does not grow by more than 8 pt. Done when: the plus and minus targets are at least 44 pt in both the product page and the cart, and the stepper looks the same at a glance.
- [ ] **Recently viewed row on the product page** (feature) — `CourtStreet/Model/MarketStore.swift` and `CourtStreet/Buyer/ProductDetailView.swift`. In MarketStore add an in-memory `recentlyViewed: [UUID]` (most recent first, no duplicates, capped at 8, reset on launch) and a `noteViewed(_ id: UUID)` function. In ProductDetailView, call `noteViewed` from `.task` and show a "Recently viewed" row below "More like this" with the other recently viewed active listings, excluding the current one. Hide the row when it is empty. Done when: after opening three different products, the third product page shows the first two under "Recently viewed", and a relaunch clears the row.

## Done

- [x] **Purchase protection line in checkout** (feature, 2026-11-23) — `CourtStreet/Buyer/CartView.swift`. Shield row under the checkout summary card.
- [x] **Honest "Added to cart" toast** (bug, 2026-11-23) — `CourtStreet/Model/MarketStore.swift`, `CourtStreet/Buyer/ProductDetailView.swift`. `addToCart` returns false when stock capped the quantity; the product page shows "Only N available" instead.
- [x] **"More like this" on the product page** (feature, 2026-11-23) — `CourtStreet/Buyer/ProductDetailView.swift`. Row of up to 6 active same-category listings below the details.
- [x] **Shipping estimate on listing cards** (feature, 2026-11-23) — `CourtStreet/Shared/Components.swift`. "+$X shipping" under the price, from `store.shippingQuote(for:)`; hidden when there's no quote.
- [x] **Accessibility labels on icon-only buttons** (accessibility, 2026-11-23) — `CourtStreet/Buyer/ProductDetailView.swift`, `CourtStreet/Shared/Components.swift`. Share button and quantity stepper buttons now have spoken labels.
- [x] **One fee name across buyer and admin screens** (copy, 2026-11-23) — `CourtStreet/Buyer/CartView.swift`, `CourtStreet/Admin/AdminViews.swift`. Cart row now "Buyer fees"; admin tile now "Service fees earned".

## Blocked
