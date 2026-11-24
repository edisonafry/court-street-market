# Improvement backlog

Small improvements for the automated loop (`/improve-loop`). The **app-auditor** agent adds items, the **app-improver** agent does one per cycle, and finished work lands on the `auto-improve` branch for review before anything is merged into `main`.

People can add items too. Use the same format and put the most valuable ones first.

## Open


- [ ] **Bigger hit area on the remove-photo button** (accessibility) — `CourtStreet/Seller/CreateListingView.swift`, the "Remove photo" `Button` overlay (about lines 144-156). The xmark glyph at `.title3` with `.padding(6)` gives a hit area near 32 pt. Give the button label `.frame(width: 44, height: 44)` and `.contentShape(Circle())`, and keep the overlay at `.topTrailing` so the icon stays in the photo's corner. Done when: the remove-photo hit area is at least 44 x 44 pt, and the photo still shows the same white-and-black icon in its top-right corner.
- [ ] **Seller weekly-sales chart reads real orders** (bug) — `CourtStreet/Seller/SellerDashboardView.swift` (the `weekly` constant and the "Weekly sales" chart), `CourtStreet/Model/MarketStore.swift` (add a computed property next to `sellerMonth`). The chart shows fixed bars for Oct 27 to Nov 17 with the caption "Actual results", so it never changes and doesn't match the month tiles above it. Build four week buckets that end in the current week, with labels from today's date, and sum each bucket's `subtotal` from `mySales` by `placedAt`. Replace `weekly` with that data and keep `ChartPoint` as the chart's type. Done when: the bar labels are the last four week starts relative to today, the newest bar goes up after the seller's buyer places an order, and a week with no orders shows a zero bar instead of being dropped.
- [ ] **Saved items as a grid on iPad** (iPad layout) — `CourtStreet/Shared/SavedItemsView.swift`. The list is one column of `ListingRow` on every size class. Read `@Environment(\.horizontalSizeClass)`. When it is `.regular`, show the same `LazyVGrid(columns: Layout.listingColumns, spacing: 18)` of `ListingCard` that `SearchView` uses. Keep `ListingRow` in a `LazyVStack` on iPhone, and keep `ReadableScroll` with the empty state as it is. Done when: on an iPad simulator hearted items show as a card grid, and on iPhone the list is unchanged.
- [ ] **Search field placeholder doesn't clip at large text sizes** (accessibility) — `CourtStreet/Shared/Components.swift`, `SearchFieldButton` (`.frame(height: 48)` at about line 222). The fixed height cuts off the `.body` placeholder "Search products or sellers…" when Dynamic Type is set to a large accessibility size. Replace it with `.frame(minHeight: 48)` and `.padding(.vertical, 12)`, keeping the existing padding, background and stroke. Done when: at the largest accessibility text size the placeholder is fully visible on Home and in the Search tab, and at default text size the field is still at least 48 pt tall.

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
- [x] **Search results as a grid on iPad** (iPad layout, 2026-11-24) — `CourtStreet/Buyer/SearchView.swift`. Regular width shows a listing-card grid; iPhone keeps the row list.
- [x] **Clearer tax wording in the cart and checkout** (copy, 2026-11-24) — `CourtStreet/Buyer/CartView.swift`. Empty state reads "Estimated tax (enter a state)"; 0% states read "Sales tax (none in XX)".
- [x] **Bigger star-rating targets with a selected state** (accessibility, 2026-11-24) — `CourtStreet/Buyer/OrdersView.swift`. Rating-form stars are 44 x 44 pt buttons, and the chosen star is marked selected for VoiceOver.
- [x] **Name the listing form fields for VoiceOver** (accessibility, 2026-11-24) — `CourtStreet/Seller/CreateListingView.swift`. Five listing fields now announce their visible names instead of placeholders.
- [x] **Cart and checkout ignore sold-out or deactivated items** (bug, 2026-11-24) — `CourtStreet/Buyer/CartView.swift`, `CourtStreet/Model/MarketStore.swift`, `CourtStreet/Buyer/ProductDetailView.swift`. Cart empty state, Place order, the badge, and "in your cart" now use purchasable lines only.
- [x] **Category chips that scale and have 44 pt tap areas** (accessibility, 2026-11-24) — `CourtStreet/Shared/Components.swift`. Chips grow with Dynamic Type and are at least 44 pt tall.

## Blocked
