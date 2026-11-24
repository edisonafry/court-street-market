# Improvement backlog

Small improvements for the automated loop (`/improve-loop`). The **app-auditor** agent adds items, the **app-improver** agent does one per cycle, and finished work lands on the `auto-improve` branch for review before anything is merged into `main`.

People can add items too. Use the same format and put the most valuable ones first.

## Open

- [ ] **Honest "Added to cart" toast** (bug) — `CourtStreet/Model/MarketStore.swift`, `CourtStreet/Buyer/ProductDetailView.swift`. `addToCart` silently caps at stock, but the product page still says "Added to cart". Make `addToCart` return whether the quantity changed, and show "Only N available" when it didn't. Done when: adding past the stock limit shows the stock message instead.
- [ ] **"More like this" on the product page** (feature) — `CourtStreet/Buyer/ProductDetailView.swift`. Below the details, add a horizontal row of up to 6 active listings in the same category (excluding the current one) using `ListingCard`, each linking to its `ListingRoute`. Done when: opening the Canvas daypack shows other Bags listings and tapping one opens it.
- [ ] **Shipping estimate on listing cards** (feature) — `CourtStreet/Shared/Components.swift`. On `ListingCard`, under the price, show "+$X shipping" from `store.shippingQuote(for:)` in caption style, or nothing when there's no quote. Done when: Home cards show a shipping estimate to the buyer's ZIP.
- [ ] **Accessibility labels on icon-only buttons** (accessibility) — search `CourtStreet/` for `Image(systemName:` inside `Button` labels with no text. Add `.accessibilityLabel` to each. Done when: every icon-only button has a spoken label.

## Done

- [x] **Purchase protection line in checkout** (feature, 2026-11-23) — `CourtStreet/Buyer/CartView.swift`. Shield row under the checkout summary card.

## Blocked
