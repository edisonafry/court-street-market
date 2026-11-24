# Improvement backlog

Small improvements for the automated loop (`/improve-loop`). The **app-auditor** agent adds items, the **app-improver** agent does one per cycle, and finished work lands on the `auto-improve` branch for review before anything is merged into `main`.

People can add items too. Use the same format and put the most valuable ones first.

## Open


- [ ] **Announce the selected rejection reason to VoiceOver** (accessibility) — `CourtStreet/Admin/AdminViews.swift`, `RejectReasonSheet` (the preset `Button`s, about lines 392–400). The checkmark marks the chosen preset visually only. Add `.accessibilityAddTraits(reason == preset ? .isSelected : [])` to each preset button label and keep the checkmark. Done when: with VoiceOver on, the preset that matches the reason is announced as selected and the others are not, and the sheet looks the same.
- [ ] **Taller Edit and Stock controls on seller listing rows** (accessibility) — `CourtStreet/Seller/SellerListingsView.swift`, `SellerListingCard` (the bottom `HStack` ends in `.controlSize(.small)`, about line 151). The Edit or "Fix & resubmit" button and the Stock stepper are small-sized, so their tap areas are under 44 pt tall. Keep the ellipsis menu as is, and make the Edit button and the Stock stepper regular size, or give each a 44 pt minimum height. Done when: both controls have a tap area at least 44 pt tall, and the row still fits on a 375 pt-wide iPhone without the Stock stepper or buttons wrapping or clipping.
- [ ] **Taller Accept, Edit and Ignore buttons in the AI suggestion card** (accessibility) — `CourtStreet/Seller/CreateListingView.swift`, the `HStack` with the Accept, Edit and Ignore buttons (about lines 289–308, `.controlSize(.small)`). Those buttons are small-sized and under 44 pt tall. Use the regular control size for the three buttons, or give each label a 44 pt minimum height, and leave the suggestion text and the apply logic unchanged. Done when: all three buttons are at least 44 pt tall with the suggestion card open, in light and dark mode, and the row still fits at iPhone SE width at the default text size.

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
- [x] **Bigger hit area on the remove-photo button** (accessibility, 2026-11-24) — `CourtStreet/Seller/CreateListingView.swift`. Remove-photo hit area is 44 x 44 pt; the icon stays in the top-right corner.
- [x] **Seller weekly-sales chart reads real orders** (bug, 2026-11-24) — `CourtStreet/Seller/SellerDashboardView.swift`, `CourtStreet/Model/MarketStore.swift`. Weekly chart shows the last four calendar weeks from real orders; empty weeks are zero bars.
- [x] **Saved items as a grid on iPad** (iPad layout, 2026-11-24) — `CourtStreet/Shared/SavedItemsView.swift`. Regular width shows a listing-card grid; iPhone keeps the row list.
- [x] **Search field placeholder doesn't clip at large text sizes** (accessibility, 2026-11-24) — `CourtStreet/Shared/Components.swift`. Search field grows with Dynamic Type; default height stays at least 48 pt.
- [x] **Empty state when the account search matches nothing** (bug, 2026-11-24) — `CourtStreet/Admin/AdminViews.swift`. Admin account search shows the system "No Results" view when nothing matches.
- [x] **Bigger tap target on the listing row ellipsis menu** (accessibility, 2026-11-24) — `CourtStreet/Seller/SellerListingsView.swift`. The row's ellipsis menu has a 44 x 44 pt tap area.
- [x] **Honest desktop upload card in the listing form** (copy, 2026-11-24) — `CourtStreet/Seller/CreateListingView.swift`. Card says CSV import is planned; the button shows "Desktop upload isn't in this demo" with no address.
- [x] **Listing card titles reserve two lines** (accessibility, 2026-11-24) — `CourtStreet/Shared/Components.swift`. Card titles reserve two lines so prices line up across a row.
- [x] **Seller cards on Home grow with large text** (accessibility, 2026-11-24) — `CourtStreet/Buyer/HomeView.swift`. Home seller cards use minimum and maximum widths instead of fixed ones, so they can grow with text.
- [x] **Welcome title scales with Dynamic Type** (accessibility, 2026-11-24) — `CourtStreet/Shared/WelcomeView.swift`. Title uses the large-title text style, so it grows with text size and wraps centered.
- [x] **Multi-item orders say how many more items they hold** (copy, 2026-11-24) — `CourtStreet/Buyer/OrdersView.swift`. Order rows with more than one item show "+ N more" after the first title.
- [x] **Name the verified-seller badge for VoiceOver on the product page** (accessibility, 2026-11-24) — `CourtStreet/Buyer/ProductDetailView.swift`. The verified badge is labeled "Verified seller" for VoiceOver.
- [x] **Stock toast counts what is left after the cart** (copy, 2026-11-24) — `CourtStreet/Buyer/ProductDetailView.swift`. When the cart already holds the item, the stock toast says how many more are available.

## Blocked
