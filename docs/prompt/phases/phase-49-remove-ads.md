# Phase 49: Pay once to remove ads

Goal: a person who wants no ads pays once on Google Play and never sees one again, on this
phone and on the next one.

Held. It is built only when installs are in the thousands and the user wants income from the
app. On 2026-12-28 there were 114 installs. What can be done today with no phase: in AdMob,
under Blocking controls, block the gambling and loan categories. Google calls blocking best
effort (https://support.google.com/admob/answer/3150176, to check when it is done).

Proposed on 2026-12-28 and asked for by the user the same day. Decisions 93 (whether to sell at
all, and the price) and 94 (the package) apply: see "Decisions" in `decisions.md`. No table, no
migration and no new local database version. Its words go into the translation files of Phase
40. It touches the Expense Tracker in one place (rule 1): for a person who has paid, the banner
under `CashBar` on the cash book's main screen is not drawn.

### 49.1 What it would build

- **One product on Google Play**, bought once and never used up. Settings on Android gets a
  row "Remove ads" with the price as Google Play gives it for that country (never typed into
  the app), Buy, and "Restore purchase".
- **What "no ads" switches off.** `Ads.start()` is not called from `lib/boot.dart`: no consent
  message, no ad asked for. `AdBanner` draws nothing at the foot of any type's main screen, and
  the Settings row "Ad privacy choices" is hidden. The ads package and the AdMob id in
  `AndroidManifest.xml` stay, so the download does not shrink. Trap: Google's ads code may
  start a part of itself before any Dart code runs (to check in the AdMob guide when the phase
  starts). So the app promises only what holds: no ad is asked for or shown, no consent message.
- **The paid state** is kept with the device's settings (`SettingsController`) and read before
  `Ads.start()`, so it holds with no connection and no banner flashes at the start. Google
  Play stays the truth: at a start with a connection the app asks it again. Only the answer
  "not owned" (a refund) brings the ads back, never a failed request. Pending is not yet paid.
- **On a new phone.** The purchase belongs to the Google account of the Play Store on the
  phone, not to the Cash Flow sign-in. With that account on the new phone the app finds it at
  the first start with a connection (`restorePurchases()`, answered on `purchaseStream`), and
  "Restore purchase" asks again by hand. Nothing of it is in Supabase: a shared book shares none.
- **The package** is `in_app_purchase` (3.3.2 by flutter.dev on pub.dev on 2026-12-28). Its
  size is not known: it is measured first with `tool/android_size.sh` and asked again if it is
  over 0.5 MB (rule 14). Each purchase is confirmed with `completePurchase`, or Google refunds it
  after three days (https://developer.android.com/google/play/billing/integrate on 2026-12-28).
- **The web app** has no ads and the package does not run there: nothing is sold, no row shows.
- **"Support the app"**, a page in Help on Android and the web, for people who cannot pay:
  what the ads pay for, and three free ways to help, which are the rating row of Phase 48,
  sharing the app, and the Send feedback row of Phase 34.
- **Privacy.** "Ads on Android" in `lib/core/legal/privacy_policy.dart` says that a person
  who paid sees no ads, that Google Play handles the payment and that the app keeps only the
  fact "paid" on the phone. `web/privacy/index.html` and the Play Store form follow it.

### 49.2 What the user does, and what a session cannot check

- A session cannot buy. In Play Console the user sets up payments (whether the user's country
  can be paid: Play's list of supported places, to check), makes the product and sets a price
  for each country; Pakistan and India are 60% of the people. Play in Pakistan is said not to
  take JazzCash or Easypaisa directly (one third-party guide, to verify): hence the support page.
- With licence testers, on two phones: buy; see no banner after a restart with no connection;
  restore on the second phone; refund in Play Console and see the banner come back.

### 49.3 What it must never do

- Put anything that is free today behind payment, now or in a later phase.
- Show an ad to a person who paid, or take "paid" away because Google Play was not reached.
- Ask people to buy anywhere but in the Settings row and on the support page.

### 49.4 Tests

One small file (rule 9), for the one rule that money hangs on: from the kept state and Google
Play's answer (owned, not owned, pending, no answer) whether ads run. Paid with no answer
stays paid; pending is not paid; not owned brings the ads back.

### Acceptance criteria

- [ ] Decisions 93 and 94 are ticked. The download was measured with and without the package.
- [ ] After a purchase no banner, no consent message and no "Ad privacy choices" row show, in
      every type, also at a start with no connection.
- [ ] A second phone with the same Google account has no ads after its first start with a
      connection, and "Restore purchase" says what it found.
- [ ] A refund brings the ads back. A failed request to Google Play changes nothing.
- [ ] The web app sells nothing. "Support the app" opens on both. The privacy texts agree.
- [ ] Nothing that was free is locked. For a person who has not paid, the Expense Tracker and
      every type are unchanged, with the banner where it was (rule 1).
