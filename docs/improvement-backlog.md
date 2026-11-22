# Improvement backlog

Small improvements for the automated loop (`/improve-loop`). The **app-auditor** agent adds items, the **app-improver** agent does one per cycle, and finished work lands on the `auto-improve` branch for review before anything is merged into `main`.

People can add items too. Use the same format and put the most valuable ones first.

## Open

- [ ] **Purchase protection line in checkout** (feature) — `CourtStreet/Buyer/CartView.swift`. Under the summary card in `CheckoutView`, add a row with a shield icon: "Purchase protection: full refund if your order doesn't arrive or isn't as described." Done when: the line appears in checkout in light and dark mode.
- [ ] **"More like this" on the product page** (feature) — `CourtStreet/Buyer/ProductDetailView.swift`. Below the details, add a horizontal row of up to 6 active listings in the same category (excluding the current one) using `ListingCard`, each linking to its `ListingRoute`. Done when: opening the Canvas daypack shows other Bags listings and tapping one opens it.
- [ ] **Shipping estimate on listing cards** (feature) — `CourtStreet/Shared/Components.swift`. On `ListingCard`, under the price, show "+$X shipping" from `store.shippingQuote(for:)` in caption style, or nothing when there's no quote. Done when: Home cards show a shipping estimate to the buyer's ZIP.
- [ ] **Accessibility labels on icon-only buttons** (accessibility) — search `CourtStreet/` for `Image(systemName:` inside `Button` labels with no text. Add `.accessibilityLabel` to each. Done when: every icon-only button has a spoken label.

## Done

## Blocked
