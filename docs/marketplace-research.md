# What other marketplaces do well

Research notes for Court Street Market, Team 3 (AIS 2200), compiled November 2026. For each marketplace: what it's known for, what it does well, and what that means for this app. Each idea is tagged **V1 now**, **V1 polish** (small enough to add before the demo), or **V2+** (matches the memo's deferred list or needs a backend).

## At a glance

| Marketplace | Best at | Fee model (US) | Idea for us |
|---|---|---|---|
| **eBay** | Huge catalog, AI listing from a photo, seller tools | Seller pays a final value fee (category based, about 13–15%) | Photo-to-draft listing, bulk listing for small businesses |
| **Facebook Marketplace** | Local discovery, zero friction, social trust | Free for local pickup; seller fee on shipped orders | Total cost (shipping + tax) shown up front, AI price suggestion from nearby items |
| **Depop** | Gen-Z resale, style-first browsing, seller storefronts | No seller commission since July 2024; buyer pays up to 5% + $1; sellers pay processing (3.3% + $0.45) | Storefront personality, "boost" as optional paid promotion (V2) |
| **Mercari** | Simple shipping, buyer protection | Went buyer-fee in 2024, then **brought back a 10% seller fee in January 2025** because buyer fees reduced sales; buyers pay 3.6% protection | Evidence our "no buyer fees" requirement is the right call |
| **Vinted** | No seller fees at all, prepaid labels | Buyer pays a mandatory "Vinted fee" (buyer protection) | Prepaid label flow, clear protection messaging |
| **Poshmark** | Social selling, offers, bundles | Seller pays 20% (flat $2.95 under $15); buyer pays flat shipping | Offers and bundle discounts |
| **Etsy** | Handmade and small-business storefronts | Listing fee + 6.5% transaction fee + processing | Shop branding, "Star Seller" badges, made-to-order listings |
| **OfferUp** | Local + shipping hybrid, verified profiles | Free local; seller fee on shipped | Identity-verified badge, ratings on response time |

## What the best ones have in common

1. **Listing takes under a minute.** eBay's "magical listing" turns a photo into a draft title, description, and item details; eBay says it cut listing steps by about half, and more than 10 million sellers have used its AI tools. Facebook Marketplace added Meta AI listing drafts and price suggestions from similar nearby items in March 2026.
   **Us:** We already do this (AI description + comparable-price range). **V1 polish:** pre-fill the title and category from the photo too, and show "Based on N similar items" next to the price range.

2. **The buyer sees the real total before paying.** Facebook's November 2025 update shows total cost, including shipping and tax, before checkout, plus order-status notifications.
   **Us:** Done in this release: live shipping quotes per seller (weight + distance zone + carrier) and state sales tax, recalculated as the address changes. **V1 polish:** show the estimated shipping on listing cards ("+$7 shipping to 60614").

3. **Fees are a strategic choice, and buyers hate surprise fees.** Depop and Vinted moved fees onto buyers; Mercari tried it and **reversed in January 2025** after it reduced transactions. Our memo requires *no fee added to the buyer*. That's a selling point worth saying out loud in the demo: Court Street charges sellers a transparent 8% that they see before and after the sale, and buyers pay only item + shipping + tax.

4. **Trust is designed in, not bolted on.** Verified badges (OfferUp, Etsy), detailed ratings, buyer protection messaging (Mercari, Vinted), and in-app payments so money only moves when the item ships.
   **Us:** **V1 now:** verified-seller badge, ratings, secure checkout. **V1 polish:** a "Purchase protection" line in checkout ("Full refund if it doesn't arrive or isn't as described"). **V2+:** fraud and bot detection (memo-deferred), dispute flow.

5. **Shipping is one tap for the seller.** Vinted and Mercari generate prepaid labels automatically; Facebook added prepaid labels and order tracking in one dashboard in 2026.
   **Us:** Done: sellers buy a label at the same rate the buyer paid, or enter their own tracking. **V1 polish:** auto-select the carrier the buyer paid for (done in this release) and show a printable label preview.

6. **Storefronts give small businesses an identity.** Etsy and Depop shops have logos, banners, bios, and featured items.
   **Us:** **V1 now:** storefront logo (memo requirement). **V2+:** colors, fonts, banners (memo-deferred).

7. **Discovery keeps buyers coming back.** Saved searches with alerts, "similar items", recently viewed, price-drop notifications (eBay, Poshmark, Mercari).
   **Us:** **V1 polish:** "Recently viewed" row and "More like this" on the product page (both use data we already have). **V2+:** notifications and recommendations (memo: discussed, not committed for V1).

8. **Negotiation and bundles (resale apps).** Poshmark and Mercari let buyers make offers; Poshmark bundles cut shipping when buying several items from one seller.
   **Us:** Our cart already combines one seller's items into **one package with one shipping charge**, which is effectively a bundle discount. **V2+:** Make an Offer.

9. **Social and collaborative features.** Facebook Marketplace (November 2025) added reactions, comments, and shared shopping with friends.
   **Us:** **V2+:** out of scope for V1 (the memo lists social-media integration as an open question).

10. **AI helps buyers too.** Facebook suggests questions to ask a seller; eBay added an AI assistant for buyer messages.
    **Us:** **V2+:** we have no messaging in V1 (open question 13).

## Recommended next steps before Dec 1 (small, high-impact)

1. Shipping estimate on listing cards and the product page (product page done).
2. "Purchase protection" line in checkout.
3. "More like this" row on the product page.
4. In the demo script, call out the **no buyer fees** decision and the Mercari reversal as evidence.

## Sources

- Depop fee change: [The Daily Aus](https://www.thedailyaus.com.au/news/depop-removing-seller-fee-buyers-charged-nstead), [Depop newsroom](https://news.depop.com/depop-makes-selling-free-in-australia-helping-people-earn-more-from-fashion-resale/), [Value Added Resource](https://www.valueaddedresource.net/depop-drops-seller-fees-australia/)
- eBay AI listing tools: [eBay Inc. newsroom](https://www.ebayinc.com/stories/news/ebay-launches-seller-tools-to-save-time-boost-profits-and-build-trust/), [Digital Commerce 360](https://www.digitalcommerce360.com/2025/08/14/ebay-new-technology-sellers-open25/), [Chain Store Age](https://chainstoreage.com/ebay-expands-magical-listing-ai-capabilities-photo-listings)
- Facebook Marketplace updates: [Meta, Nov 2025](https://about.fb.com/news/2025/11/facebook-marketplace-gets-a-glow-up/), [Meta, Mar 2026](https://about.fb.com/news/2026/03/facebook-marketplace-new-meta-ai-tools-make-selling-faster-and-easier/), [TechCrunch](https://techcrunch.com/2025/11/13/facebook-marketplace-gets-new-collaborative-and-social-features-meta-ai-integrations)
- Mercari fees: [Mercari help: changes to our fee structure](https://mercari.com/us/help_center/article/2517), [Mercari fee FAQ](https://www.mercari.com/us/help_center/article/2518)
- Vinted fees: [Vinted help: Buyer Protection fee](https://www.vinted.com/help/342), [Vinted price list](https://www.vinted.com/pricelist)
- Poshmark, Etsy, and OfferUp fee figures are from their public seller pages as of 2025 and should be rechecked before quoting them.
