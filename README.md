# Court Street Market

A local marketplace app connecting buyers and sellers around Athens, Ohio. This is the interactive iOS prototype for **AIS 2200 Systems Analysis & Design, Team 3** (Ohio University, Fall 2026), built for the PA4 final demonstration.

**Team 3:** Gabriel Boyden · Milan Djukic · Edison Fry · Owen Orille · Max Russ · Owen Sahr

<p>
  <img src="Design/screenshots/02-buyer-home.png" width="200" alt="Buyer home">
  <img src="Design/screenshots/07-seller-create-listing.png" width="200" alt="Seller create listing">
  <img src="Design/screenshots/10-admin-approvals-dark.png" width="200" alt="Admin approvals (dark mode)">
</p>

## Running the app

Requires a Mac with **Xcode 26 or later** (built with Xcode 27.2). The app targets iOS 18 and later.

1. Open `CourtStreet.xcodeproj` in Xcode.
2. Choose an iPhone simulator (for example **iPhone 18 Pro**) from the device menu at the top.
3. Press **⌘R**.

On the welcome screen, tap **Buyer**, **Seller**, or **Admin** to jump into that role. The **Account** tab has a role switcher, so you can move between roles without signing out.

Everything runs on built-in sample data, and the data resets every time the app relaunches. There is no backend, and no real payments or shipments are made.

## What it covers

The app follows the Version 1 requirements from the team's PA1–PA3 work.

**Buyer**
- Home feed with featured collections, categories, and top local sellers
- Search with category, price, condition, and stock filters
- Product pages, cart, and one checkout across sellers (card, Apple Pay, PayPal), with no buyer fees
- Order tracking with carrier links, then a star rating after delivery

**Seller**
- Dashboard with sales, orders, payout, and a "needs your attention" list
- Listing from a photo, with **AI listing help**: a description draft and a price range from similar items, which the seller can accept, edit, or ignore
- Automatic approval: complete listings go live right away, listings missing a photo or description are blocked, and possible policy violations go to an admin
- The service fee is shown before listing and on every order
- Small-business extras: stock, SKUs, and a storefront logo
- Shipping with a purchased label or the seller's own tracking number

**Administrator**
- Marketplace overview built from actual results (sales, commission, top categories, top sellers)
- An exception queue for flagged listings and seller applications; every rejection requires a reason
- Account search, suspend, and deactivate

The **Account → Version 1 scope** screen shows every feature with its status: Version 1, deferred to Version 2, or pending stakeholder confirmation. AI business summaries for admins are deferred to Version 2.

## Placeholders to confirm

These values are stand-ins until stakeholders confirm them:

- **Service fee:** 8% (`MarketStore.serviceFeeRate`)
- **Prohibited-item terms** used by the policy check (`ListingValidator.prohibitedTerms`)
- **Logo:** the "CS" mark in `Design/` is a placeholder

## AI listing help

Suggestions use Apple's on-device language model when the device supports Apple Intelligence. Otherwise, or if the model takes longer than 7 seconds, the app uses a written template instead. The price range always comes from comparable listings in the sample data.

## Demo shortcuts (Debug builds)

Launch arguments jump straight to a screen, which is handy for rehearsing or taking screenshots:

```
-demoRole buyer|seller|admin
-demoTab  home|search|cart|orders|account        (buyer)
          overview|listings|sell|orders|account  (seller)
          overview|approvals|accounts|account    (admin)
-demoCart YES          start with two items in the cart
-demoAppearance dark   or light / system
```

Add them in Xcode under **Product → Scheme → Edit Scheme → Run → Arguments**.

## Project layout

```
CourtStreet/
  App/        App entry point and root navigation
  Model/      Data models, the shared store, sample data, listing validation, AI assistant
  Buyer/      Home, search, product, cart, checkout, orders
  Seller/     Dashboard, create listing, listings, fulfillment
  Admin/      Overview, approvals, accounts
  Shared/     Welcome and registration, account, shared components
  Design/     Theme colors, buttons, and the CS logo
Design/       Logo source and screenshots
```

The app supports light and dark mode, and runs at up to 120 Hz on ProMotion iPhones.
