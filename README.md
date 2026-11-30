# Court Street Market

A general online marketplace connecting buyers with independent sellers and small businesses across the US. This repo holds the interactive iOS prototype for the **AIS 2200 Systems Analysis & Design** Marketplace App project (Ohio University, Fall 2026), built by **Team 3** for the PA4 final demonstration.

<p>
  <img src="Design/screenshots/01-welcome.png" width="160" alt="Welcome and sign-in">
  <img src="Design/screenshots/02-buyer-home.png" width="160" alt="Buyer home">
  <img src="Design/screenshots/07-seller-create-listing.png" width="160" alt="Seller create listing">
  <img src="Design/screenshots/10-admin-approvals-dark.png" width="160" alt="Admin approvals (dark mode)">
</p>

## Contents

1. [Quick start](#quick-start)
2. [People](#people)
3. [Project background](#project-background)
4. [Timeline](#timeline)
5. [User roles](#user-roles)
6. [Requirements and how the app meets them](#requirements-and-how-the-app-meets-them)
7. [Non-functional requirements](#non-functional-requirements)
8. [Version 1 scope and deferred features](#version-1-scope-and-deferred-features)
9. [Process models](#process-models)
10. [Design decisions](#design-decisions)
11. [Feedback received and changes made](#feedback-received-and-changes-made)
12. [Open questions](#open-questions)
13. [Placeholder values](#placeholder-values)
14. [Data model](#data-model)
15. [PA4 demo walkthrough](#pa4-demo-walkthrough)
16. [Demo shortcuts](#demo-shortcuts)
17. [Running on your own iPhone, iPad, or Mac](#running-on-your-own-iphone-ipad-or-mac)
18. [Technical notes](#technical-notes)
19. [Known limitations](#known-limitations)
20. [Project layout](#project-layout)
21. [Marketplace research](#marketplace-research)
22. [Source documents](#source-documents)

---

## Quick start

Requires a Mac with **Xcode 26 or later** (built and tested with Xcode 27.2). The app targets iOS 18 and later.

1. Open `CourtStreet.xcodeproj` in Xcode.
2. In the device menu at the top, choose where to run it:
   - an **iPhone** or **iPad** simulator (tested on iPhone 18 Pro and iPad Pro 11-inch). In Xcode 27 the simulator window lives in **Device Hub** (Xcode → Open Developer Tool → Device Hub).
   - **My Mac (Designed for iPad)** to run it as a Mac app (Apple silicon Macs).
   - a connected **iPhone**. See [Running on your own iPhone, iPad, or Mac](#running-on-your-own-iphone-ipad-or-mac).
3. Press **⌘R**.

On the welcome screen, tap **Buyer**, **Seller**, or **Admin** to jump into that role. The **Account** tab has a role switcher, so you can move between roles without signing out.

The prototype version (1.1, 1.2, …) appears only when signed in as **Admin**, under Account → About. It goes up by 0.1 with every push to `main` (`scripts/bump-version.sh`; install the check with `cp scripts/hooks/pre-push .git/hooks/pre-push`).

Everything runs on built-in sample data, and the data resets every time the app relaunches. There is no backend, and no real payments, shipping labels, or emails are sent.

---

## People

| Who | Role |
|---|---|
| **Team 3:** Gabriel Boyden, Milan Djukic, Edison Fry, Owen Orille, Max Russ, Owen Sahr | Analysis & Design team; built this prototype |
| **Professor Scavo** | AIS 2200 instructor; grades each project activity and gives written feedback |
| **Hyland Software stakeholders** | The client in the course case. In the Discovery Session, stakeholder Dan asked for listing assistance. One PA3 slide spells the company "Hyland"; the memo and archive use "Hyland". |
| **Industry mentor** | Course mentor whose schedule moved the PA3 presentations to November 17 |

Questions about grading, deadlines, or the assignment go to Professor Scavo through Canvas, Microsoft Teams, or email.

---

## Project background

**The client:** Hyland Software runs an existing online marketplace.

**The problem:** The app looks outdated, and financial performance and user engagement are declining. Navigation is confusing, and vendor onboarding and item approvals are done by hand, which creates bottlenecks.

**The goal:** Modernize the marketplace so it feels more intuitive, automated, and responsive. That means one payment process, shipping tracking, and analytics, so the app is easier for sellers, better for buyers, and brings growth back to the platform.

**Court Street Market** is Team 3's name for the redesigned app. The name and OU-green colors nod to the team's home (Court Street is uptown Athens's brick main street), but the marketplace itself is general: sellers and buyers anywhere in the US, with shipping and sales tax calculated for each address. The original concept was local to Athens; the scope was widened in November 2026 so the product isn't limited to one region.

---

## Timeline

| Stage | Date | Deliverable | Status |
|---|---|---|---|
| PA1 · Discovery | October 6, 2026 | Requirements memo (70 pts) | Submitted. Scored 64/70. |
| PA2 · Requirements & processes | October 13, 2026 | PowerPoint presentation (150 pts) | Submitted 2:25 PM. No grade posted at the time of writing. |
| PA3 · Design checkpoint | November 17, 2026 | Design review deck, 3–5 screens (100 pts) | Submitted 2:22 PM. No grade posted at the time of writing. |
| Prototype | November 19–20, 2026 | This SwiftUI app | Built and tested in the iOS Simulator. |
| **PA4 · Final demonstration** | **December 1, 2026** | Upload due 2:00 PM. Team 3 presents at **2:50 PM** on Microsoft Teams (200 pts). | Upcoming |

**PA4 format:** a 25-minute slot, with a 12–15 minute presentation followed by Q&A. Upload a PDF or PowerPoint. Every team member presents.

---

## User roles

| Role | What they need |
|---|---|
| **Buyer** | A clean, easy interface; one checkout; reliable shipping tracking; a way to leave feedback for sellers |
| **Individual seller** | A fast, phone-first way to list: take a photo and post it in a few taps, with no complicated settings. One-of-a-kind items; returns only when an item arrives damaged, wrong, or not as described |
| **Small-business seller** | Everything individual sellers get, plus catalog management, inventory tracking, storefront branding, and a verified badge. Takes returns for any reason within 14 days |

Both seller types pay the same 8% service fee. The app compares them side by side under **Compare seller types** (on the Create account screen and in Account → Selling).
| **Administrator** | Automated vendor onboarding and item approvals, account governance, and a marketplace dashboard |

---

## Requirements and how the app meets them

The requirements come from the PA1 memo. The status column shows how the prototype handles each one: **Built** works in the app; **Simulated** looks real in the demo but uses no real service; **Partial** covers part of the requirement; **Not built** is missing.

### All users

| Requirement | Status | Where in the app |
|---|---|---|
| **Registration:** sign up as a buyer, individual seller, or small-business seller with email and password, no username, no admin approval. Show an error naming each missing or invalid field. | Built | Welcome → **Create account** |
| **Authentication:** log in, log out, reset a forgotten password by email. MFA for roles still to be confirmed. | Partial | Sign-in checks the email and password format, but there are no real accounts. "Forgot password?" shows a confirmation without sending an email. MFA is labeled *Pending stakeholder* in Account → Security. |
| **Account management:** view and edit your own profile and settings, and no one else's. | Partial | Account shows the profile; appearance, seller type, and logo can be changed. Editing name and email isn't built. |
| **Device support:** every V1 function works on phone, tablet, and desktop browsers. | Partial | The prototype is a native app, not a website. It runs on **iPhone**, **iPad** (wider layouts and a sidebar), and **Mac** (as "Designed for iPad" on Apple silicon). A production version would add a responsive web front end. See [Technical notes](#technical-notes). |
| **Display mode:** switch between light and dark mode, and remember the choice. | Built | Account → Display → Appearance |

### Individual sellers

| Requirement | Status | Where in the app |
|---|---|---|
| **Listing creation:** create a listing from your phone by taking or choosing photos. | Built | Seller → **Sell**: add up to 6 photos (Take photo, Choose from library, or Use demo photo); the first is the cover. Buyers swipe through them on the product page; tapping a photo opens it full screen with pinch or double-tap zoom (sellers can do the same from Listings and the Sell form). |
| **Mandatory fields:** block publishing if there's no photo or no description. | Built | Submitting shows exactly what's missing. Title, category, and price are also required. |
| **Automatic approval:** approve a listing automatically once every mandatory field passes, with no manual review. | Built | Valid listings go live instantly ("Approved automatically. You're live!"). Listings that may break policy go to an admin instead; see [Placeholder values](#placeholder-values). |
| **AI listing assistance:** suggest a description and a price range from similar items; the seller can accept, edit, or ignore both. | Built | Sell → **Listing assistant**. Accepted text gets an "AI draft" badge, and listings made with it show an "AI" tag. |
| **Listing management:** edit, deactivate, and delete your own listings, and see each one's status. | Built | Seller → **Listings**, filtered by Active, In review, Needs changes, and Inactive |
| **Fee transparency:** see the service fee as a percentage of sales, before and after an item sells. | Built | Before: the "You earn" box on the Sell form. After: the payout breakdown on each order. |
| **Returns and refunds:** respond to a buyer's return request. Damaged, wrong, or not-as-described items always get a full refund (purchase protection); a change of mind can be refunded or declined with a reason. A refund reverses the payout and returns the service fee. | Simulated | Seller → **Orders** → **Returns** (sample order CS-1029), and "Return requests" on the Overview. No money moves. |
| **Shipping:** buy and print a label from USPS, UPS, or FedEx, or enter your own tracking number, and see when the item is delivered. | Simulated | Seller → **Orders** → an order. The label price for each carrier is calculated for that package's weight and distance, and the carrier the buyer paid for is preselected. Labels aren't really purchased. |

### Small-business sellers (includes everything above)

| Requirement | Status | Where in the app |
|---|---|---|
| **Catalog management:** manage many items, with setup from a laptop and daily upkeep from a phone. | Partial | Many items and phone upkeep are built. Laptop setup is represented by an "Email me a desktop upload link" button. |
| **Inventory tracking:** record each item's quantity, update it after each sale, and show how many remain. | Built | Stock field and stepper on Listings. Checkout reduces stock, and the dashboard flags low stock. |
| **Storefront branding:** upload a logo shown on your storefront. | Built | Account → Selling → **Storefront logo** |

### Buyers

| Requirement | Status | Where in the app |
|---|---|---|
| **Search and browse:** search items from any vendor and get results quickly. | Built | Home and **Search**, with filters for category, price, condition, and stock, plus sorting |
| **Checkout:** one checkout with credit card, Apple Pay, or PayPal, and no buyer fee. | Simulated | Cart → **Checkout**. Orders split per seller automatically. Shipping is quoted for each seller's package (weight, distance zone, carrier, delivery dates; Standard or Express) and sales tax is estimated for the ship-to state. Both update live when the address changes. Buyer fees stay $0.00. Listing cards also show the estimated shipping to the buyer's ZIP. No real payment is taken. |
| **Order history:** view past orders. | Built | Buyer → **Orders** |
| **Shipping tracking:** see each order's shipping progress, with a link to the carrier's site. | Built | Orders → an order. Links open the real USPS, UPS, or FedEx tracking page (sample tracking numbers won't match a real package). |
| **Ratings and feedback:** leave a star rating and comment for a seller after a purchase. | Built | Appears on delivered orders |
| **Returns and refunds:** request a return on a delivered order within 14 days of delivery and see the refund amount before sending it. Small businesses accept any reason; individual sellers accept damaged, wrong, or not-as-described items. If a seller declines a change of mind, the buyer can still request a protected return. | Simulated | Orders → a delivered order → **Return or refund**. Try CS-1038 (small business) and CS-1033 (individual seller) to see the difference. |

### Administrators

| Requirement | Status | Where in the app |
|---|---|---|
| **Vendor onboarding:** approve new vendor applications automatically when all fields are valid. | Built | Valid applications are counted as auto-onboarded on the Overview. Applications that fail a check land in Approvals → **Sellers**. |
| **Account governance:** search, review, suspend, and deactivate accounts. | Built | Admin → **Accounts**: swipe or long-press an account |
| **Marketplace dashboard:** revenue, top sellers, top products by trend and category, and vendor performance in one place. | Built | Admin → **Overview** (weekly sales, commission, top categories, top sellers) |
| **Mobile access:** use the dashboard and account review from a phone. | Built | The whole admin role runs on iPhone |

---

## Non-functional requirements

| Requirement | How the prototype addresses it |
|---|---|
| **Usability:** a simpler, modern interface with no unnecessary steps | Bottom tab bar, full-width buttons, one-screen checkout, and a five-step buyer flow |
| **Performance:** fast pages and search, especially on phones | All data is local, so screens and search respond instantly. The app runs at up to 120 Hz on ProMotion iPhones. PA2 proposed a 3-second search target; PA3 dropped the number on instructor feedback. |
| **Security:** users only see and change what they're allowed to | Each role sees only its own screens. Real security needs a backend and isn't part of the prototype. |
| **Accessibility:** usable by people with different needs | VoiceOver labels on custom controls, the system's adjustable text sizes, adjustable quantity steppers, and color plus text for every status |
| **Device compatibility:** works on any device | iPhone, iPad, and Mac; see [Known limitations](#known-limitations) |
| **Reliability:** errors don't create duplicate orders or charges (PA2) | The Place order button locks while payment processes, so a double tap can't place two orders |
| **Scalability:** supports growth and new features | Code is split by role and feature, and the data layer is one shared store that a real backend could replace |

---

## Version 1 scope and deferred features

**In Version 1:** accounts, listings, checkout, inventory, shipping, ratings, and administration.

**Deferred to later versions:** storefront customization beyond the logo (colors, fonts, images), seller analytics, AI-generated sales summaries, fraud and bot detection, recurring purchases and subscriptions, and multi-language support. Notifications and recommended items were discussed but not committed to for Version 1.

**AI decision:** AI listing help (description and price suggestions) is in Version 1, and advanced AI business summaries are deferred. The admin Overview shows this on screen: it reports actual results, with a card marking the AI summary as *Deferred · V2*. This answers the PA1 feedback that the AI's Version 1 status was unclear.

The in-app **Account → Version 1 scope** screen lists every feature with a *Version 1*, *Deferred · V2*, or *Pending stakeholder* badge.

---

## Process models

### Seller onboarding and listing (PA2)

| Step | Who | What happens |
|---|---|---|
| 1 | Seller | Registers and submits a seller profile (individual or small business) |
| 2 | Admin / system | Reviews and approves the seller (automatic when every field is valid) |
| 3 | Seller | Uploads a listing from the seller home screen, on mobile or desktop |
| 4 | System | Validates the listing automatically and calculates fees |
| 5 | Seller | Reviews the fees and confirms the listing |
| 6 | Admin / system | Approves or rejects the listing |
| 7 | System | Publishes the listing and tracks inventory |

**Rejection loop:** an admin returns the profile (step 2) or the listing (step 6) with a reason, and the seller revises and resubmits. In the app, rejected listings show the admin's reason and a **Fix & resubmit** button, and a resubmitted listing goes back to admin review.

### Purchase and fulfillment (PA2)

- **Unified checkout:** Apple Pay, PayPal, and credit card in one flow
- **Shipping and inventory:** integrated carrier labels or manual tracking entry; inventory updates after each sale
- **Automated rollbacks:** the system automatically refunds failed payments, so admins don't reconcile by hand (not built in the prototype; payments can't fail)

### Requirements traced to the process (PA2)

| Requirement | Shows up in the process as |
|---|---|
| Zero-touch onboarding | Valid vendors are approved without manual admin review |
| Automated rollbacks | Refunds happen without manual reconciliation |
| Mandatory listing data | Listings missing photos or descriptions are blocked |

---

## Design decisions

From the PA3 design review:

- **Branding:** OU-green headers and colors (`#00694E`). The placeholder "CS" logo pairs a serif monogram with two rows of bricks, a nod to Court Street.
- **Mobile-first:** the bottom tab bar keeps core functions in the natural thumb zone.
- **Minimal UI with clear buttons:** high-contrast, full-width buttons reduce effort and point to the next step.
- **Linear buyer flow:** forward-only paths to prevent drop-off: Home → Search → Product → Cart → Checkout.
- **Consolidated purchasing:** address, shipping, and payment live in one checkout block.
- **Post-purchase loop:** delivery tracking leads straight into rating the seller.

Added in the prototype: light and dark mode, full-bleed product images, zoom transitions into product pages, haptic feedback, and celebratory confirmation screens.

---

## Feedback received and changes made

**PA1 scores (64/70):** Executive overview 10/10 · Functional requirements 19/20 · Non-functional requirements 9/10 · Assumptions & constraints 9/10 · MVP definition 7/10 · Open questions 10/10

**What Professor Scavo said about PA1:** He credited the team for separating individual and business sellers, identifying automated approvals, and considering mobile use and shipping, and for asking good follow-up questions. The biggest deduction was the MVP: the memo listed AI descriptions and pricing as requirements but left their Version 1 status unclear. Stakeholder Dan wanted listing assistance, so deferring it would need a reason and stakeholder sign-off. He also distinguished regular sales reports from AI interpretation of those reports.

| Feedback | Change | Where it shows |
|---|---|---|
| Define what AI listing help fits in V1 (PA1, PA2) | AI listing help is in V1; advanced AI summaries are deferred | Sell → Listing assistant; admin Overview's *Deferred · V2* card |
| Clarify required seller fields (PA2) | Required fields are marked with errors | Registration and the Sell form |
| Avoid a three-second promise (PA2) | Usability is shown in steps, not seconds | Five-step buyer flow |
| Keep seller analytics (PA2) | The dashboard keeps sales and payout data | Seller → Overview |

The stakeholders liked the team's priorities, carrier dependencies, and seller analytics, and all three stay.

---

## Open questions

From the PA1 memo, with how the prototype currently handles each:

| # | Question | Prototype's current answer |
|---|---|---|
| 1 | What information is required to create each account type? | Name, email, password; business name for small businesses |
| 2 | What criteria allow automatic approval of a seller or product? | Products: photo, title, category, description, price, and no flagged terms. Sellers: identity and bank details verified. |
| 3 | Which products or categories are prohibited? | Placeholder word list; see [Placeholder values](#placeholder-values) |
| 4 | What violations lead to suspension or deactivation? | Admin judgment; accounts show report counts |
| 5 | Do buyers need an account, or is guest checkout supported? | Account required |
| 6 | Which payment provider or methods? | Credit card, Apple Pay, PayPal (simulated) |
| 7 | How are service fees calculated, and do they differ by seller type? | 8% for every seller |
| 8 | Which shipping providers, and who enters shipping info? | USPS, UPS, FedEx; the buyer picks Standard or Express and pays the quoted rate, and the seller buys the label or enters tracking |
| 9 | What can buyers and sellers see about each other? | Buyers see seller name, location, rating, and reviews; sellers see the buyer's name and shipping address |
| 10 | Can sellers respond to ratings, and can admins remove reviews? | Not built |
| 11 | Which reports matter most to admins and small businesses? | Sales, orders, payout, low stock; admin sales, commission, categories, top sellers |
| 12 | How much storefront customization? | Logo only (V1) |
| 13 | Can buyers and sellers message each other? | Not built; marked *Pending stakeholder* |
| 14 | What performance target for search and common actions? | No number set (see PA2 feedback) |
| 15 | Is two-factor authentication required for everyone or certain roles? | Not built; marked *Pending stakeholder* |
| 16 | How should bots and fraud be detected? | Deferred to a later version |
| 17 | Are AI descriptions and pricing in V1? | Yes, decided in PA3 |
| 18 | Is social-media integration in V1? | No; only a Share button on product pages |
| 19 | What transaction volume and concurrent users should be supported? | Not applicable to the prototype |
| 20 | How will stakeholders measure increased engagement? | Open |

---

## Placeholder values

These stand in until stakeholders confirm them:

| Value | Current setting | Where in the code |
|---|---|---|
| Service fee | 8% of each sale, same for all sellers | `MarketStore.serviceFeeRate` in `CourtStreet/Model/MarketStore.swift` |
| Prohibited-item terms | alcohol, beer, vape, firearm, weapon, replica, counterfeit, fake id, prescription | `ListingValidator.prohibitedTerms` in `CourtStreet/Model/MarketStore.swift` |
| Logo | "CS" monogram on OU green | `Design/cs-logo.svg` and `CourtStreet/Design/CSLogo.swift` |
| Shipping rates | Zone (1–8) and weight tables approximating 2025–26 commercial rates for USPS Ground Advantage, USPS Priority Mail, UPS Ground, and FedEx Home Delivery. Production would use a rate API (EasyPost, Shippo, or the carriers). | `ShippingService` in `CourtStreet/Model/ShippingTax.swift` |
| Sales tax | Combined state + average local rate per state (Tax Foundation, 2025), charged on items. Production would use a tax service (Avalara, Stripe Tax). | `USState.all` in `CourtStreet/Model/ShippingTax.swift` |
| Item weights | Set per sample listing; new listings use a typical weight for their category | `Category.typicalWeight` in `CourtStreet/Model/Models.swift` |
| Sample data | 7 sellers, 21 listings, sample orders, 2 seller applications, 7 accounts | `CourtStreet/Model/SampleData.swift` |

---

## Data model

The CA5 conceptual model (*EF EER MODEL.pdf*) has a **User Profile** supertype with **Buyer** and **Seller** subtypes, and Seller splits into **Individual** and **Storefront**. Account age comes from the date joined. A buyer creates many sales records; a seller lists many inventory items and receives many payouts. Each sales record matches one checkout and can lead to zero or one refund.

How the prototype maps it:

| Conceptual entity | In the code |
|---|---|
| User Profile | `UserAccount` (admin view) |
| Buyer | The signed-in buyer in `MarketStore` |
| Seller (Individual / Storefront) | `Seller`, with `kind: .individual` or `.business` |
| Inventory item | `Listing` (with `stock` and `sku`) |
| Sales record / checkout | `Order` and `OrderLine`. One checkout creates one order per seller, with its own shipping charge, carrier service, and sales tax. |
| Payout | `Order.payout` (subtotal minus the service fee) |
| Refund | Not modeled |

---

## PA4 demo walkthrough

A suggested 12–15 minute path through the app, following the course's guidance to tie screens to requirements:

1. **Welcome (≈1 min):** show registration errors, then continue as **Buyer**.
2. **Buyer flow (≈4 min):** Home → a featured collection → product (Shipping tab shows the estimate to your ZIP) → Add to cart → Checkout. In checkout, switch **Standard → Express** and edit the address (for example, change the state to Oregon and the ZIP to 97214; the ZIP has to match the state) to show shipping and tax recalculating live. Pay with Apple Pay → confirmation → Track order → rate a delivered order. Point out "Buyer fees $0.00" and the carrier link. Then open CS-1033 (from an individual seller) → **Return or refund** to show that only damaged, wrong, or not-as-described items qualify, versus CS-1038 (a small business), which also offers "Changed my mind".
3. **Seller flow (≈4 min):** switch to **Seller** in Account. Overview → Sell. Submit an empty form to show blocking. Add a photo, title, and category, then use the **Listing assistant** and accept it. Submit to show automatic approval. Then list something that trips the policy check (for example, "Vintage beer sign") to show it going to admin review. Point out the fee and "You earn" box. Orders → **Returns** → CS-1029: refund the buyer and show the payout reversing. Account → **Compare seller types** to explain individual versus small-business sellers.
4. **Admin flow (≈3 min):** switch to **Admin**. Overview: actual results versus the *Deferred · V2* AI card. Approvals: reject the flagged listing with a reason, then approve a seller application. Accounts: suspend an account.
5. **Wrap-up (≈1 min):** Account → **Version 1 scope** screen, and changes made from feedback.

**Before presenting:**
- Present from a real iPhone mirrored to the Mac (iPhone Mirroring app, or QuickTime with a cable), or from the Mac build (My Mac, Designed for iPad). Avoid a streamed simulator preview; it lags. Make the window large enough to read over Teams.
- With a free Apple developer account, the app on your phone stops opening after 7 days. Reinstall with ⌘R the day before.
- Relaunch the app right before presenting so the sample data starts fresh.
- Request one AI suggestion beforehand so the on-device model is loaded.
- Turn on Do Not Disturb.
- Optionally, tag a known-good commit (for example `pa4-demo`) to fall back to.

---

## Demo shortcuts

In Debug builds, launch arguments jump straight to a screen, which is handy for rehearsing or taking screenshots:

```
-demoRole buyer|seller|admin
-demoTab  home|search|cart|orders|account        (buyer)
          overview|listings|sell|orders|account  (seller)
          overview|approvals|accounts|account    (admin)
-demoCart YES          start with two items in the cart
-demoAppearance dark   or light / system
```

Add them in Xcode under **Product → Scheme → Edit Scheme → Run → Arguments**.

---

## Running on your own iPhone, iPad, or Mac

**iPhone or iPad (free Apple ID works):**
1. Plug the device into the Mac and tap **Trust**. On the device, turn on Settings → Privacy & Security → **Developer Mode** and let it restart.
2. In Xcode, add your Apple ID under Settings → **Accounts**.
3. Select the **CourtStreet** target → **Signing & Capabilities**, and set **Team** to your Personal Team. The repo has Edison's team selected, so teammates need to pick their own.
4. Pick the device in the top device menu and press **⌘R**. The first time, approve the developer on the device: Settings → General → **VPN & Device Management**.

Apps signed with a free account stop opening after 7 days; press ⌘R again to reinstall.

**Mac:** choose **My Mac (Designed for iPad)** in the device menu and press ⌘R (Apple silicon Macs). The app opens in a resizable window with the iPad layout and sidebar.

**Over Teams:** share the Mac app's window, or mirror your phone with the **iPhone Mirroring** app (or QuickTime → New Movie Recording → choose the iPhone, which needs a data cable).

---

## Technical notes

- **Language and frameworks:** Swift and SwiftUI, with Swift Charts for the dashboards and PhotosUI for picking photos. No third-party packages.
- **AI listing help:** uses Apple's on-device language model (Foundation Models) when the device supports Apple Intelligence. Otherwise, or if the model takes longer than 7 seconds, the app uses a written template. The price range always comes from comparable listings in the sample data. Nothing is sent to a server.
- **Native refresh rate:** `Info.plist` sets `CADisableMinimumFrameDurationOnPhone`, so animations can run at 120 Hz on ProMotion iPhones.
- **State:** all data lives in memory in one shared `MarketStore` and resets on relaunch. The light/dark choice is saved.
- **Shipping and tax:** `ShippingTax.swift` computes a distance zone from the seller's and buyer's state and ZIP, then prices each package from carrier rate tables by billable weight (packing adds 0.25 lb; carriers round up to the next pound). Delivery dates add the seller's handling days and the service's transit days, skipping weekends. Sales tax uses the ship-to state's combined rate.
- **iPad and Mac layout:** screens use `ReadableScroll` to keep content at a comfortable width; listing grids add columns as the screen widens; tabs become a sidebar on iPad and Mac (`.sidebarAdaptable`).
- **Why native iOS:** the memo calls for responsive web on phone, tablet, and desktop. The team chose a native prototype that runs on iPhone, iPad, and Mac for the demo; a production version would add a web front end for Android and Windows users.

---

## Known limitations

- No backend: no real accounts, payments, shipping labels, emails, or notifications
- No MFA, buyer–seller messaging, or review moderation
- Sample listing photos are openly licensed images from Openverse (credits in [docs/photo-credits.md](docs/photo-credits.md)); a few sample listings without a good match still show category art
- Returns and refunds are simulated: no return label is created and no money moves. The return window is counted as 21 days from the order, because orders don't store a delivery date
- Sign-in checks format only; any valid-looking email and password signs in as the sample buyer, except an account an admin suspended or deactivated. Registering with an email that already has an account is refused
- The "Demo: continue as" buttons and the buyer's "Demo: move to …" order button skip sign-in and tracking for the presentation; a real build would remove them
- Buyers can choose a purchase protection reason (damaged, wrong, not as described) without proof; a real build would ask for photos before refunding
- Shipping rates and tax are estimates from built-in tables, not live carrier or tax-service quotes; shipping isn't taxed in any state
- Delivery dates ignore holidays
- Sample tracking numbers don't match real packages
- No Android or web version (see [Technical notes](#technical-notes))

---

## Project layout

```
CourtStreet/
  App/        App entry point and root navigation
  Model/      Data models, shared store, sample data, listing validation, AI assistant,
              shipping and sales tax (ShippingTax.swift)
  Buyer/      Home, search, product, cart, checkout, orders
  Seller/     Dashboard, create listing, listings, fulfillment
  Admin/      Overview, approvals, accounts
  Shared/     Welcome and registration, account, shared components
  Design/     Theme colors, buttons, and the CS logo
Design/       Logo source and screenshots
docs/         Marketplace research (what eBay, Depop, Facebook Marketplace, etc. do well)
Info.plist    ProMotion opt-in (merged with Xcode's generated settings)
```

---

## Marketplace research

[docs/marketplace-research.md](docs/marketplace-research.md) compares eBay, Facebook Marketplace, Depop, Mercari, Vinted, Poshmark, Etsy, and OfferUp: what each does well, their fee models, and which ideas fit V1 versus later versions.

---

## Source documents

These team and course files informed this README. They aren't in the repo; ask a teammate for copies.

- **Project 1 AIS2200 Team3.pdf:** PA1 Discovery & Requirements memo
- **PA2 - AIS2200.pptx:** PA2 Requirements & Process presentation
- **PA3 - AIS2200 - Team 3.pptx:** PA3 Design Review presentation
- **AIS2200-Marketplace.md:** course archive with assignment instructions, rubrics, announcements, and instructor feedback
- **EF EER MODEL.pdf:** CA5 conceptual data model
