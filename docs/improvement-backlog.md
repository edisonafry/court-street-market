# Improvement backlog

Small improvements for the automated loop (`/improve-loop`). The **app-auditor** agent adds items, the **app-improver** agent does one per cycle, and finished work lands on the `auto-improve` branch for review before anything is merged into `main`.

People can add items too. Use the same format and put the most valuable ones first.

## Open


- [ ] **Listing ratings update after a buyer reviews an order** (bug) — `CourtStreet/Model/MarketStore.swift`, `submitReview(orderID:stars:comment:)` (about lines 236–248). Today only the seller's rating and review count change, so the product page and listing cards keep the old listing rating. Also update each listing in `order.lines` with the same stars, using the running average the seller code already uses (rating times count, plus stars, divided by count plus one). Done when: a 4-star review on an order whose listing shows 4.5 from 10 reviews makes the product page show 4.5 with 11 reviews, the seller's rating still changes, and the review still appears on the Orders screen.
- [ ] **Refunded orders leave the seller's payout and order count** (bug) — `CourtStreet/Model/MarketStore.swift`, `sellerMonth` (about lines 305–310). The "Available payout" tile adds `payout` for every delivered order, so refunded ones still count. Use `netPayout` there (it is 0 when refunded). Count only non-refunded orders in the Orders tile, so it matches the gross-sales tile. Done when: refunding a delivered order with a $36.80 payout lowers Available payout by $36.80 and Orders by one, and Gross sales still drops by the order's subtotal.
- [ ] **Price suggestion uses the true median for an even number of comparables** (bug) — `CourtStreet/Model/ListingAssistant.swift`, `priceRange(category:condition:comparables:)` (line 77). `prices[prices.count / 2]` picks the upper middle price when the count is even. Average the two middle prices in that case. Done when: two New-condition comparables at $10 and $20 in the same category give a range of $13 to $17 and an Accept price of $15.00, instead of $17 to $23 and $20.
- [ ] **Suspend and deactivate dialog describes only what the demo does** (bug) — `CourtStreet/Admin/AdminViews.swift`, the confirmation dialog message in `AdminAccountsView` (about line 497). The message says the user "will be signed out and can't buy or sell", but `MarketStore.setStatus` only changes the label in the admin list. Nothing signs out or blocks buying or listing. Reword the message to say that, for example, "This demo only changes the status shown here. Sign-in, buying and selling aren't blocked." Done when: the dialog text makes no claim about sign-out or blocked purchases or listings, and the Reactivate swipe action is unchanged.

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
- [x] **ZIP field in checkout address grows with large text** (accessibility, 2026-11-24) — `CourtStreet/Buyer/CartView.swift`. The ZIP field can grow, and State and ZIP stack vertically at accessibility text sizes.
- [x] **Listing card titles reserve two lines** (accessibility, 2026-11-24) — `CourtStreet/Shared/Components.swift`. Card titles reserve two lines so prices line up across a row.
- [x] **Seller cards on Home grow with large text** (accessibility, 2026-11-24) — `CourtStreet/Buyer/HomeView.swift`. Home seller cards use minimum and maximum widths instead of fixed ones, so they can grow with text.
- [x] **Welcome title scales with Dynamic Type** (accessibility, 2026-11-24) — `CourtStreet/Shared/WelcomeView.swift`. Title uses the large-title text style, so it grows with text size and wraps centered.
- [x] **Multi-item orders say how many more items they hold** (copy, 2026-11-24) — `CourtStreet/Buyer/OrdersView.swift`. Order rows with more than one item show "+ N more" after the first title.
- [x] **Name the verified-seller badge for VoiceOver on the product page** (accessibility, 2026-11-24) — `CourtStreet/Buyer/ProductDetailView.swift`. The verified badge is labeled "Verified seller" for VoiceOver.
- [x] **Stock toast counts what is left after the cart** (copy, 2026-11-24) — `CourtStreet/Buyer/ProductDetailView.swift`. When the cart already holds the item, the stock toast says how many more are available.
- [x] **Announce the selected rejection reason to VoiceOver** (accessibility, 2026-11-24) — `CourtStreet/Admin/AdminViews.swift`. The matching preset in the rejection sheet is announced as selected.
- [x] **Taller Edit and Stock controls on seller listing rows** (accessibility, 2026-11-24) — `CourtStreet/Seller/SellerListingsView.swift`. Edit button and Stock stepper have at least a 44 pt tap height.
- [x] **Taller Accept, Edit and Ignore buttons in the AI suggestion card** (accessibility, 2026-11-24) — `CourtStreet/Seller/CreateListingView.swift`. The three suggestion buttons have at least a 44 pt tap height.

## Blocked
