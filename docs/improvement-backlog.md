# Improvement backlog

Small improvements for the automated loop (`/improve-loop`). The **app-auditor** agent adds items, the **app-improver** agent does one per cycle, and finished work lands on the `auto-improve` branch for review before anything is merged into `main`.

People can add items too. Use the same format and put the most valuable ones first.

## Open


- [ ] **Name the listing form fields for VoiceOver** (accessibility) — `CourtStreet/Seller/CreateListingView.swift`, the `TextField`s at about lines 204, 343, 356, 367 and 378. Each has a visible `label(...)` above it, but no accessibility label, so VoiceOver reads only the placeholder ("e.g. Canvas daypack", "$0.00", "1", "NLG-DP-SND"). Add `.accessibilityLabel` to each with the visible text: "Product title", "Description", "Price (USD)", "Stock", "SKU (optional)". Done when: VoiceOver on the Create listing screen announces "Price (USD), text field" for the price field instead of the placeholder.
- [ ] **Cart and checkout ignore sold-out or deactivated items** (bug) — `CourtStreet/Buyer/CartView.swift` (empty check at line 11, Place order `.disabled` at line 270), `CourtStreet/Model/MarketStore.swift` (`cartCount` at line 116), `CourtStreet/Buyer/ProductDetailView.swift` (`inCart` in `buyBar` at line 243). The cart screen and checkout test `store.cart.isEmpty`, but the list shows `store.cartItems`, which drops unpurchasable lines. If a seller deactivates the only item in a cart, the tab badge still shows a count, the screen shows an empty summary instead of the empty state, and Place order stays enabled. Change the empty checks to `cartItems.isEmpty`, make `cartCount` sum only `cartItems` quantities, and make the product page "in your cart" line read `cartItems`. Done when: after deactivating the only cart item in the seller's listings, the cart badge reads 0, the cart shows "Your cart is empty", and no Place order button is shown.
- [ ] **Category chips that scale and have 44 pt tap areas** (accessibility) — `CourtStreet/Shared/Components.swift`, `ChipButton` (`.frame(height: 36)` at about line 245). The fixed height clips the title at larger Dynamic Type sizes, and the tap area is 36 pt. Replace the fixed height with `.frame(minHeight: 36)` and add `.padding(.vertical, 4)` so the hit area is at least 44 pt, keeping the capsule look. The chip is used in `HomeView`, `SearchView` and `SellerListingsView`, so no call-site changes are needed. Done when: at the largest accessibility text size (Settings > Accessibility > Larger Text) the chip labels are fully visible, and at default size each chip is at least 44 pt tall.
- [ ] **Bigger hit area on the remove-photo button** (accessibility) — `CourtStreet/Seller/CreateListingView.swift`, the "Remove photo" `Button` overlay (about lines 144-156). The xmark glyph at `.title3` with `.padding(6)` gives a hit area near 32 pt. Give the button label `.frame(width: 44, height: 44)` and `.contentShape(Circle())`, and keep the overlay at `.topTrailing` so the icon stays in the photo's corner. Done when: the remove-photo hit area is at least 44 x 44 pt, and the photo still shows the same white-and-black icon in its top-right corner.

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

## Blocked
