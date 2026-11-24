# Improvement backlog

Small improvements for the automated loop (`/improve-loop`). The **app-auditor** agent adds items, the **app-improver** agent does one per cycle, and finished work lands on the `auto-improve` branch for review before anything is merged into `main`.

People can add items too. Use the same format and put the most valuable ones first.

## Open


- [ ] **Bigger tap target on the listing row ellipsis menu** (accessibility) — `CourtStreet/Seller/SellerListingsView.swift`, the `Menu` label `Image(systemName: "ellipsis.circle").font(.title3)` (about line 144). The icon-only menu has a hit area well under 44 pt. Give the label `.frame(width: 44, height: 44)` and `.contentShape(Rectangle())`, keeping the icon size and the existing `accessibilityLabel`. Done when: the ellipsis hit area is at least 44 x 44 pt in the Accessibility Inspector, and the Edit button, Stock stepper and spacing look unchanged on iPhone and iPad.
- [ ] **Honest desktop upload card in the listing form** (copy) — `CourtStreet/Seller/CreateListingView.swift`, `desktopCard` (about lines 413 to 424). The "Email me a desktop upload link" button shows a toast with a made-up address and says a link was sent, but no email or CSV import exists. Reword the card body to say desktop CSV import is planned for a later release, and have the button show the toast "Desktop upload isn't in this demo" with no address. Keep the button. Done when: tapping the button shows no email address and no "link sent" wording, and the card makes no claim about a feature the app doesn't have.
- [ ] **Listing card titles reserve two lines** (accessibility) — `CourtStreet/Shared/Components.swift`, the `ListingCard` title `Text(listing.title)` (about line 367, currently `.lineLimit(1)`). One line cuts off most titles at larger text sizes. Change it to `.lineLimit(2, reservesSpace: true)` so every card keeps the same title height and the prices line up across a grid row. Done when: a long title shows both lines at the largest accessibility text size, and prices line up across a row of cards on iPhone and iPad.
- [ ] **Seller cards on Home grow with large text** (accessibility) — `CourtStreet/Buyer/HomeView.swift`, the seller card in the horizontal row (about lines 128 to 142). The fixed `.frame(width: 108)` on the card and `.frame(width: 84)` on the name clip the rating line at accessibility sizes. Change the card to `.frame(minWidth: 108)` and the name to `.frame(maxWidth: 84)`. Done when: at the largest accessibility text size, each Home seller card shows its full name and rating without clipping, and at default size the cards look the same as before.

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

## Blocked
