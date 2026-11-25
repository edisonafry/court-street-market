# Improvement backlog

Small improvements for the automated loop (`/improve-loop`). The **app-auditor** agent adds items, the **app-improver** agent does one per cycle, and finished work lands on the `auto-improve` branch for review before anything is merged into `main`.

People can add items too. Use the same format and put the most valuable ones first.

## Open


- [ ] **Buyer copy promises emails the demo never sends** (copy) — `CourtStreet/Buyer/OrdersView.swift` (lines 293 and 364), `CourtStreet/Buyer/CartView.swift` (line 382). "Court Street emails you a free return label" and "We'll email your receipt" describe email delivery that the demo doesn't do (the label toast was already fixed). Use in-app wording instead: "A free return label is included." and "Your receipt and tracking appear under Orders as each seller ships." Done when: no string under `CourtStreet/Buyer/` says Court Street or we will email anything (a search for "email" in those files only finds the sign-in and address fields).
- [ ] **Hide Reactivate for paused listings with no stock** (bug) — `CourtStreet/Seller/SellerListingsView.swift` (the row's `Menu`, the `else if listing.status == .inactive` branch). Reactivating a paused listing with stock 0 makes it "Active" while buyers see "Sold out" and can't buy it. Show Reactivate only when `listing.stock > 0`. The Stock stepper already stays visible for paused business listings, so a business seller can restock first. Done when: a paused listing with stock 0 has no Reactivate item in its menu; a paused listing with stock 1 or more still shows Reactivate; after the Stock stepper goes above 0, Reactivate appears.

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
- [x] **Listing ratings update after a buyer reviews an order** (bug, 2026-11-24) — `CourtStreet/Model/MarketStore.swift`. A review on an order now updates each listing's rating and review count, as well as the seller's.
- [x] **Refunded orders leave the seller's payout and order count** (bug, 2026-11-24) — `CourtStreet/Model/MarketStore.swift`. Already handled in 1.7: `sellerMonth` already excludes refunded orders from payout, order count, and gross sales. No code change.
- [x] **Price suggestion uses the true median for an even number of comparables** (bug, 2026-11-24) — `CourtStreet/Model/ListingAssistant.swift`. An even number of comparables now averages the two middle prices.
- [x] **Suspend and deactivate dialog describes only what the demo does** (bug, 2026-11-24) — `CourtStreet/Admin/AdminViews.swift`. The dialog says the demo only changes the status shown, and that sign-in, buying and selling aren't blocked.
- [x] **Admin sales tiles count orders placed in the session** (bug, 2026-11-24) — `CourtStreet/Admin/AdminViews.swift`, `CourtStreet/Model/MarketStore.swift`. Non-refunded session orders from the last 30 days add to the sales and fee tiles and the newest chart point; launch orders are excluded.
- [x] **Admin top categories and top sellers include session orders** (bug, 2026-11-24) — `CourtStreet/Admin/AdminViews.swift`, `CourtStreet/Model/MarketStore.swift`. Top categories and top sellers add this session's orders to the sample figures and re-sort.
- [x] **Bigger tap area on the search field's clear button** (accessibility, 2026-11-24) — `CourtStreet/Buyer/SearchView.swift`. The clear button has a 44 x 44 pt tap area; the icon and label are unchanged.
- [x] **Let business sellers set stock on inactive listings** (bug, 2026-11-24) — `CourtStreet/Seller/SellerListingsView.swift`. Business sellers see the Stock stepper on inactive listings too, so they can restock before reactivating.
- [x] **Bigger tap area and VoiceOver label on the search sort menu** (accessibility, 2026-11-24) — `CourtStreet/Buyer/SearchView.swift`. The sort control is at least 44 pt tall and reads "Sort results, currently …" to VoiceOver.
- [x] **Bigger tap area on the "View cart" link under the product page button** (accessibility, 2026-11-24) — `CourtStreet/Buyer/ProductDetailView.swift`. The "N in your cart · View cart" link has at least a 44 pt tap height.
- [x] **Verified badge has a VoiceOver label on the seller Overview** (accessibility, 2026-11-24) — `CourtStreet/Seller/SellerDashboardView.swift`. The seller Overview's verified badge reads "Verified seller" to VoiceOver.
- [x] **Visible actions menu on admin account rows** (accessibility, 2026-11-24) — `CourtStreet/Admin/AdminViews.swift`. Each account row has a visible actions menu with Suspend, Reactivate and Deactivate, opening the same confirmation.
- [x] **Checkout item names wrap at large text sizes** (accessibility, 2026-11-24) — `CourtStreet/Buyer/CartView.swift`. Checkout summary item titles wrap at large text sizes; quantity and price stay on the right.
- [x] **Say "distance zone" instead of "Zone N" in shipping lines** (copy, 2026-11-24) — `CourtStreet/Buyer/CartView.swift`, `CourtStreet/Seller/SellerListingsView.swift`. Shipping lines say "distance zone N"; the checkout note explains distance zones.
- [x] **Weekly sales chart has a VoiceOver summary** (accessibility, 2026-11-25) — `CourtStreet/Seller/SellerDashboardView.swift`. VoiceOver reads each weekly bar's label and sales, then the four-week total; the visual chart is unchanged.
- [x] **Sign-in fields grow with Dynamic Type** (accessibility, 2026-11-25) — `CourtStreet/Shared/WelcomeView.swift`. Email and password fields grow with large text and stay 50 pt minimum at default size.
- [x] **Search results field grows with Dynamic Type** (accessibility, 2026-11-25) — `CourtStreet/Buyer/SearchView.swift`. The search field has a 48 pt minimum height and grows with large text.
- [x] **Featured collection card grows with large text** (accessibility, 2026-11-25) — `CourtStreet/Buyer/HomeView.swift`. The featured card has a 210 pt minimum height and grows with large text.
- [x] **Label toast stops promising an email** (copy, 2026-11-25) — `CourtStreet/Seller/SellerListingsView.swift`. The label purchase toast says the demo doesn't print or email.
- [x] **Explain the disabled Add to cart button outside buyer mode** (bug, 2026-11-25) — `CourtStreet/Buyer/ProductDetailView.swift`. Non-buyers see a caption explaining that they must sign in as a buyer to add items.
- [x] **Reopen a declined return under purchase protection** (bug, 2026-11-25) — `CourtStreet/Model/Models.swift`, `CourtStreet/Model/MarketStore.swift`, `CourtStreet/Buyer/OrdersView.swift`. After a declined change-of-mind return, the buyer can request one protected return before the deadline; change of mind is not offered again.
- [x] **Discard a price suggestion made before the category or condition changed** (bug, 2026-11-25) — `CourtStreet/Seller/CreateListingView.swift`. A price suggestion that finishes after the category or condition changed is dropped.
- [x] **Editing a sold-out business listing keeps its stock at 0** (bug, 2026-11-25) — `CourtStreet/Model/MarketStore.swift`. Saving an edit keeps a sold-out business listing at 0 stock; new business listings still start at 1 or more.
- [x] **"Based on N similar items" counts the listings behind the range** (copy, 2026-11-25) — `CourtStreet/Model/ListingAssistant.swift`. The count is the number of active same-category listings the range is based on.
- [x] **Singular counts read "1 result", "1 item" and "1 order"** (copy, 2026-11-25) — `CourtStreet/Buyer/SearchView.swift`, `CourtStreet/Buyer/HomeView.swift`, `CourtStreet/Admin/AdminViews.swift`. A count of one reads "1 result", "1 item" or "1 order".
- [x] **Price slider has a VoiceOver name and value** (accessibility, 2026-11-25) — `CourtStreet/Buyer/SearchView.swift`. The price slider reads as Maximum price, with the visible price text as its value.
- [x] **Low-stock row also counts sold-out listings** (copy, 2026-11-25) — `CourtStreet/Seller/SellerDashboardView.swift`. The seller Overview row is titled "Low or sold-out items", with the same count.
- [x] **Save action on listing cards for VoiceOver** (accessibility, 2026-11-25) — `CourtStreet/Shared/Components.swift`. Listing cards offer Save or Remove from saved in the VoiceOver actions, and hearted cards say saved.
- [x] **Service fee percentage comes from one constant** (copy, 2026-11-25) — `CourtStreet/Shared/SellerTypesView.swift`, `CourtStreet/Model/Models.swift`. The three "8%" strings are built from the service fee rate.
- [x] **Editing a paused listing keeps it paused** (bug, 2026-11-25) — `CourtStreet/Model/MarketStore.swift`, `CourtStreet/Seller/CreateListingView.swift`. Saving an edit to a paused listing keeps it paused, and the result card says it is still paused.
- [x] **Listing card titles reserve two lines** (accessibility, 2026-11-24) — `CourtStreet/Shared/Components.swift`. Card titles reserve two lines so prices line up across a row.
- [x] **Seller cards on Home grow with large text** (accessibility, 2026-11-24) — `CourtStreet/Buyer/HomeView.swift`. Home seller cards use minimum and maximum widths instead of fixed ones, so they can grow with text.
- [x] **Welcome title scales with Dynamic Type** (accessibility, 2026-11-24) — `CourtStreet/Shared/WelcomeView.swift`. Title uses the large-title text style, so it grows with text size and wraps centered.
- [x] **Multi-item orders say how many more items they hold** (copy, 2026-11-24) — `CourtStreet/Buyer/OrdersView.swift`. Order rows with more than one item show "+ N more" after the first title.
- [x] **Name the verified-seller badge for VoiceOver on the product page** (accessibility, 2026-11-24) — `CourtStreet/Buyer/ProductDetailView.swift`. The verified badge is labeled "Verified seller" for VoiceOver.
- [x] **Stock toast counts what is left after the cart** (copy, 2026-11-24) — `CourtStreet/Buyer/ProductDetailView.swift`. When the cart already holds the item, the stock toast says how many more are available.
- [x] **Announce the selected rejection reason to VoiceOver** (accessibility, 2026-11-24) — `CourtStreet/Admin/AdminViews.swift`. The matching preset in the rejection sheet is announced as selected.
- [x] **Taller Edit and Stock controls on seller listing rows** (accessibility, 2026-11-24) — `CourtStreet/Seller/SellerListingsView.swift`. Edit button and Stock stepper have at least a 44 pt tap height.
- [x] **Taller Accept, Edit and Ignore buttons in the AI suggestion card** (accessibility, 2026-11-24) — `CourtStreet/Seller/CreateListingView.swift`. The three suggestion buttons have at least a 44 pt tap height.
- [x] **A buyer can rate an order only once** (bug, 2026-11-25) — `CourtStreet/Model/MarketStore.swift`. `submitReview` returns early unless the order is delivered and has no review yet, so a double tap can't count twice.
- [x] **Singular review count in the rating label for VoiceOver** (copy, 2026-11-25) — `CourtStreet/Shared/Components.swift`. VoiceOver reads "1 review" and "2 reviews"; the visible "(N)" is unchanged.
- [x] **Resubmitting a rejected listing sends it back to admin review** (bug, 2026-11-25) — `CourtStreet/Model/MarketStore.swift`. A rejected listing with no prohibited-term flag resubmits as pending review ("Resubmitted after changes") instead of going live.

## Blocked
