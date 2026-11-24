# Improvement backlog

Small improvements for the automated loop (`/improve-loop`). The **app-auditor** agent adds items, the **app-improver** agent does one per cycle, and finished work lands on the `auto-improve` branch for review before anything is merged into `main`.

People can add items too. Use the same format and put the most valuable ones first.

## Open


- [ ] **Bigger tap targets on the listing-card heart and cart trash button** (accessibility) — `CourtStreet/Shared/Components.swift` (`saveButton` in the listing card, a 34 pt heart) and `CourtStreet/Buyer/CartView.swift` (the `Image(systemName: "trash")` remove button, around line 101). Give each control a hit area of at least 44 x 44 pt with `.frame(width: 44, height: 44)` and `.contentShape(Rectangle())` on the label. Keep the visible 34 pt heart circle the same size. Done when: tapping the corners of a 44 pt square around the heart saves the listing, and the trash button's hit area is at least 44 pt, so a tap just beside the glyph removes the item.
- [ ] **Honest price suggestion when there are no comparables** (bug) — `CourtStreet/Model/ListingAssistant.swift` (`priceRange` returns a fixed $15 to $30 with a count of 0) and `CourtStreet/Seller/CreateListingView.swift` (the suggestion card around line 262, and `apply` around line 487). When `comparableCount` is 0, the card should not show a price range or "Based on 0 similar items". Show "No similar items yet, so set your own price" instead, and make Accept apply only the description. The fixed fallback range must not reach the UI. Done when: choosing a category with no active listings (for example, after deleting the only Outdoor listings) shows that message instead of a $15 to $30 range, and tapping Accept leaves the price field empty.
- [ ] **Printable label preview before buying a label** (feature) — `CourtStreet/Seller/SellerListingsView.swift`, `SellerOrderDetailView.shippingForm` (around line 300). From the V1 polish list in `docs/marketplace-research.md` (item 5). When "Buy a label" is selected, show a label-shaped card above the buy button with a dashed border and monospaced text. It shows "Ship from" (the seller's name, `location`, and `zip` from `store.seller(order.sellerID)`), "Ship to" (`order.buyerName` and `order.address` with line breaks turned into commas), the carrier selected in the picker, and `billablePounds` when it is set. The card is display-only, with no print action. Hide it when "Enter tracking" is selected. Done when: selecting "Buy a label" shows the card with the buyer's address and the chosen carrier, and switching to "Enter tracking" hides it.
- [ ] **Search results as a grid on iPad** (iPad layout) — `CourtStreet/Buyer/SearchView.swift`, the results `LazyVStack` (around line 96). Read `@Environment(\.horizontalSizeClass)`. On a regular width, show results in `LazyVGrid(columns: Layout.listingColumns, spacing: 18)` using `ListingCard`, the same as the Home grid. Keep the `ListingRow` list on iPhone. Done when: on iPad or a regular-width Mac window, a search such as "bag" shows several listing cards per row, and on iPhone the rows look the same as before.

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

## Blocked
