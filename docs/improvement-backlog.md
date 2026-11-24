# Improvement backlog

Small improvements for the automated loop (`/improve-loop`). The **app-auditor** agent adds items, the **app-improver** agent does one per cycle, and finished work lands on the `auto-improve` branch for review before anything is merged into `main`.

People can add items too. Use the same format and put the most valuable ones first.

## Open

- [ ] **"More like this" on the product page** (feature) — `CourtStreet/Buyer/ProductDetailView.swift`. Below the details, add a horizontal row of up to 6 active listings in the same category (excluding the current one) using `ListingCard`, each linking to its `ListingRoute`. Done when: opening the Canvas daypack shows other Bags listings and tapping one opens it.
- [ ] **Shipping estimate on listing cards** (feature) — `CourtStreet/Shared/Components.swift`. On `ListingCard`, under the price, show "+$X shipping" from `store.shippingQuote(for:)` in caption style, or nothing when there's no quote. Done when: Home cards show a shipping estimate to the buyer's ZIP.
- [ ] **Accessibility labels on icon-only buttons** (accessibility) — search `CourtStreet/` for `Image(systemName:` inside `Button` labels with no text. Add `.accessibilityLabel` to each. Done when: every icon-only button has a spoken label.

## Done

- [x] **Purchase protection line in checkout** (feature, 2026-11-23) — `CourtStreet/Buyer/CartView.swift`. Shield row under the checkout summary card.
- [x] **Honest "Added to cart" toast** (bug, 2026-11-23) — `CourtStreet/Model/MarketStore.swift`, `CourtStreet/Buyer/ProductDetailView.swift`. `addToCart` returns false when stock capped the quantity; the product page shows "Only N available" instead.

## Blocked
