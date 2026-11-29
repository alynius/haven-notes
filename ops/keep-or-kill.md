# Keep-or-kill rule

Shipyard step `checkpoint`. **Confirmed by the owner on 29 Nov 2026**, as proposed the same day.

## Where the targets come from

Haven Pro has been on sale since 10 Apr 2026 (iOS; the Mac app since May). The business analysis (`research/business/business-analysis.md` §3, outside this repo) set this timeline:

| Phase | Time after launch | Paying subscribers | MRR |
|---|---|---|---|
| Launch to traction | 3–6 months (to 10 Oct 2026) | 100 | $60–100 |
| Growth | 6–12 months (to 10 Apr 2027) | 200–300 | $200–400 |
| Break-even | 12–18 months | 500–600 | $400–800 |

The first window closed on 10 Oct 2026 with no number written down. App Store Connect has the numbers; this Mac's API key can't read sales, so the owner reads them.

## The rule

**Now (by 11 Dec 2026):** the owner reads downloads, paying subscribers and proceeds since launch in App Store Connect (about 15 minutes) and writes them below.

**On 10 Apr 2027, 12 months after launch:**

| Paying subscribers | Call |
|---|---|
| 200 or more | **Double down:** fix the Pro story (below), then the App Store page and launch work |
| 50 to 199 | **Keep:** fix the one weakest step (store page, onboarding or Pro), review again on 10 Oct 2027 |
| Under 50 | **Sunset:** maintenance only. Keep the app working and on sale while it costs little, with no new features and no marketing |

**Diagnose before judging.** With 0 ratings in the US, UK and Germany, discovery may be the problem rather than the product. Fix the App Store page once before calling Sunset.

## Before any call: the Pro story

The owner chose option 1 on 29 Nov 2026: publish the sync server. It is being prepared as an open-source repository with setup docs and a security review, and goes public only with the owner's approval.

Pro is sold as "Pro unlocks sync". Sync is self-hosted: the user enters their own server address and token. But the sync server isn't published anywhere, so nobody can run one. Until that's fixed, the subscriber count measures something customers can't fully use. The owner picks one:

1. **Publish the sync server** (open source, with setup docs) so self-hosting works.
2. **Host sync** as a service.
3. **Reposition Pro** around what works today (encryption, supporting an independent app), and change the store text and site to match.

## Numbers

| Date | Downloads since launch | Paying subscribers | Proceeds since launch | Call |
|---|---|---|---|---|
| (by 11 Dec 2026) | | | | |
