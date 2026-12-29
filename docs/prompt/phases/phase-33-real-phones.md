# Phase 33: Prove the app on real phones

Goal: the faults that are already written down are mended, every account type is walked on real
Android phones for the first time, and each Android update is tried before everyone gets it.

Proposed on 2026-12-28 and asked for by the user the same day. Decisions 40 (the PDF viewer
files) and 41 (the release routine) apply and are ticked before part a starts. No table, no
migration, no new local database version and no package. Reuses the walkthrough (Phase 27), the
picture run (`test/screenshots_test.dart`) and `tool/android_size.sh` (Phase 30). No session
that built a phase ran the app on a phone, and each update lands on real books.

This phase changes the Expense Tracker in one way, and rule 1 allows only this: on the device,
someone who can only view an account can no longer add, change or delete an entry, or make a
transfer, by any path (33.2). Until now only the screens kept them from it. The Help texts and
the version line of 33.4 are corrected wording, the same for every type.

### Parts

Part a is sections 33.1 to 33.7, built in a cloud session. Then the user walks the phones
(33.8). Part b is 33.9: a session mends the list the user brings. Each part is one conversation
and ends with its own hand-over. The line that starts part b:
`Implement docs/prompt/phases/phase-33-real-phones.md, part b`

Closed by the user on 2026-12-29 without the walk of 33.8: the checklists stay for later, and a fault
is mended when it shows (`docs/checklists/README.md`, the last line).

### 33.1 The two recorded faults of the walkthrough

- Recorded in `CHANGELOG.md` (Phase 23, Open) and not mended since: when a walkthrough ends or
  is skipped, the keys of the main screen (Ctrl+I, Ctrl+O and Ctrl+F in a cash book) do nothing
  until something is clicked; and a "Null check" error is logged when the welcome gives way to
  the first walkthrough. See both happen first, in a release web build of a first run.
- The keys: `HomePage` takes them through `CallbackShortcuts` around a `Focus(autofocus: true)`.
  `_finish` in `lib/ui/guide/guide_layer.dart` gives the focus back only when the last step's
  spot is found; otherwise it stays with the layer's own `_box`, which is then disposed. The
  fix: however a walkthrough closes (its end, Skip, Back, or `GuideController._close`), the
  page under it has the focus. This holds for every type.
- The error: find its line from the stack trace. The null assertions on the way are
  `widget.guide.steps!`, `spot.box!` and `_list!` in `guide_layer.dart`, and `a.type!` in
  `GuideController`. Mend the cause; do not catch the error and go on.
- Checked by keyboard in the browser. No new screen test (rule 9).

### 33.2 A viewer is refused on the device

- Today only the screens stop a viewer: `CashBar` shows "View only: shared with you" in place
  of Cash In and Cash Out, `EntryDetails` hides Edit and Delete, and `app_router.dart` turns
  the address of Cash In back. Below them `LedgerController.addEntry`, `updateEntry`,
  `deleteEntry` and `transfer` write whatever the role is.
- What goes wrong: a role is changed to View only while a form is open. The entry is saved on
  that phone, the cloud refuses it on upload (`CloudSync` counts it in `rejected`), and it
  stays there alone: its writer sees an entry that nobody else has.
- The fix: these four refuse when the account written to cannot be edited (`Account.canEdit`;
  for a transfer, both accounts). They throw one small error of their own and write nothing.
- `EntryFormPage`, `EntryDetails` and `TransferPage` catch it, keep what was typed and say:
  "You can only view this account now. Nothing was saved."
- The rule in `app_router.dart` stays. The screen test in `test/viewer_test.dart` gives way to
  the plain tests of 33.7, as the changelog of Phase 14 said it could.
- Not in this phase: the controllers of the other types. Each has a `canEdit` that only its
  screens read. The checklists try every type as a viewer (33.6); what they find goes to part b.
  (Done on 2026-12-29, before the walk, with the user's yes: `CHANGELOG.md`.)

### 33.3 Three layouts that overflow

- **Shop, 360 px, a viewer.** `_TicketBar` in `lib/ui/shop/sell_view.dart` gives `ViewOnlyNote`
  a box 150 wide, and "View only: shared with you" with its icon needs more. The fix:
  `ViewOnlyNote` shows the two words "View only" where the sentence does not fit.
- **Invoice, 360 px.** In `lib/ui/invoices/invoice_form.dart` a line has Quantity (108 wide),
  Unit price and the line's amount (90 or more) side by side, so the unit price is cut by four
  digits. The fix: under 420 px the amount goes on a line of its own under the two fields,
  right aligned. Check with 1,250,000.00 and a currency sign of three letters.
- **Two invitations, 1280 x 700.** `InvitationBanner` shows the first invitation and "1 more
  invitation" above the page, and one pane under it overflows by 57 px. The changelog does not
  say which: find it with a scene in the picture run (that size, two rows in
  `CloudSync.invitations`, each main screen that shows the banner), then let that pane scroll.
- Each of the three becomes a scene in `test/screenshots_test.dart`, so later phases see it.
- Known and left for the walk: in Committee and Group Expenses, at 320 px or with very large
  text, the walkthrough's box lies over Add until the keyboard is closed (Phase 27, Open).

### 33.4 Help that is out of date, and the version

- `lib/ui/help/help_page.dart`, the answer to "Can two people use the same account?": "Share
  the account with their mobile number" becomes "Share the account by their Gmail address or a
  QR code". In `lib/ui/help/how_to_use_page.dart`, topic Sharing: "The person signs in with
  that mobile number and accepts the invitation" becomes "The person signs in with that Gmail
  address, or scans the code, and accepts the invitation". Bus Fare's "mobile number" is a
  passenger's own and stays.
- The version is typed by hand today: "Cash Flow 2.0.0" in `settings_page.dart` and "Version
  2.0.0" in `help_page.dart`. Both read one constant, `appVersion`, beside `appTagline` in
  `lib/core/config/brand.dart`. On the web, Settings adds the first seven letters of
  `UpdateCheck.buildId`, so it can be seen which build a browser holds; a word that Phase 32
  put at the end of that line stays. One test fails when `appVersion` differs from `version:`
  in `pubspec.yaml`. No package.

### 33.5 The GitHub build and the Android build

- `.github/workflows/pages.yml` runs `bash tool/analyze.sh` (Phase 31) and then `flutter test`
  after `flutter pub get`. Either failing stops the job, so nothing is published. Both pass on
  `main` before the step is added; the picture run skips itself there (no `SHOTS`). Trap: a
  push is then not always a release, so look at the run after the push and say in the
  hand-over whether it published.
- `android/app/build.gradle.kts`: `minSdk = flutter.minSdkVersion` becomes `minSdk = 24`
  (Android 7.0), the number Flutter gives today. It is never raised without the user's yes: a
  higher number takes updates away from phones that have the app. If Flutter or a package asks
  for more, stop and ask.
- Memory pages of 16 KB: from 1 February 2027 Google Play takes no update of an app that
  targets Android 15 or later and holds a native library not built for them (read on
  2026-12-28: https://developer.android.com/guide/practices/page-sizes). This app targets 36
  through Flutter. Build the release with `tool/android_size.sh` and check every `.so` in it
  as that page says. The hand-over lists each library, its result and the package that brings
  it. Upgrading a package to mend one is asked first.
- Only if decision 40 is answered yes: `pdf.min.mjs` and `pdf.worker.min.mjs` of pdf.js 6.2.108, the
  version `printing` 5.15.1 asks unpkg.com for, go into `web/pdfjs/`. `web/index.html` sets
  `window.dartPdfJsBaseUrl` to that folder, in a way that also holds under `/cashflow/`.
  `tool/web_cache_bust.dart` adds them to the files fetched later, and `web/sw.js` keeps them.
  About 0.5 MB compressed, after the first screen; the Android download does not change. Trap:
  an upgrade of `printing` changes the version it asks for (`_pdfJsVersion` in the package).
- If decision 40 is answered no: the privacy policy does not name unpkg.com today. "Who provides
  these services" in `lib/core/legal/privacy_policy.dart` gets one line: on the web, unpkg.com
  serves the PDF viewer the first time a preview is opened, and can see the IP address then.
  `privacyUpdated` changes, and `dart run tool/make_privacy_html.dart` makes the web page again.

### 33.6 The checklists

They live in `docs/checklists/`, plain Markdown, every line a box to tick:

- `README.md`: how to walk them, which phones, how to write down a fault (33.8).
- `whole-app.md`, once for each phone: the update from the Play version with every balance the
  same as before; the time from tap to ledger on a cold start; nothing under the status bar or
  the navigation bar; Back, as a button and as a gesture, from every form, dialog and sheet and
  out of a walkthrough; the keyboard never over the field being typed in; Google sign-in; a
  change on one phone reaching the other, and its notification; a backup made and restored;
  the ad banner covering nothing; a how-to video in its page; text at the largest size.
- One file for each of the 17 types, named by its code (`expense.md` to `instalments.md`), at
  most 40 lines: a new account and its walkthrough to the first entry; each main action, with
  the amounts to type and the total that must then show, taken from that type's tests; one
  report made a PDF and sent through the share sheet; one entry made with no connection,
  arriving later; the account shared as View only with the second phone, where nothing can be
  changed; and that type's known faults.
- Each type's list also has what only a phone can show, taken from its Open lines in
  `Prompt.md` and `CHANGELOG.md`: the contact picker; a reminder at its hour, and a tap on it
  with the app closed; the camera (a receipt, a barcode, a ticket, an invitation's QR code, a
  cloth, a bill); a USB scanner; printing and a receipt printer; WhatsApp; a paper or a ticket
  sent as a picture; the Committee wheel, its haptics and the spin seen live on phone B.
- `release.md`, as decision 41 is answered: the routine before each Android update. Raise
  `version:`, build, and upload to Play's internal testing track; read its pre-launch report;
  update a phone that holds the released app with a book in it, and walk `whole-app.md`; then
  production as a staged rollout, 20% for two days and then everyone, halted if Android vitals
  or a person reports a fault. Play Console Help describes both (to check when the phase
  starts): https://support.google.com/googleplay/android-developer/answer/9845334 and
  https://support.google.com/googleplay/android-developer/answer/6346149
- `findings.md`: empty but for its heading and one example line.

### 33.7 Tests

Few (rule 9):

- as a viewer, `addEntry`, `updateEntry`, `deleteEntry` and `transfer` are refused, and
  `entries`, `entry_changes` and `sync_outbox` hold exactly what they held;
- a transfer of 500 from an account that can be edited into one that can only be viewed is
  refused, and neither side is written;
- an editor's and an owner's entries are saved as before;
- `appVersion` is the version in `pubspec.yaml`.

### 33.8 What the user does, and what a session cannot check

A session has no phone and no Play Console. It cannot try Google sign-in, a push, the ad
banner, TalkBack, a printer or WhatsApp, and cannot tell whether the build on Play is `main`.

- **Phones.** Phone A: the cheapest or oldest Android phone at hand, with the app from Google
  Play and a book in it. Phone B: a second phone with another Google account, best on Android
  15 or 16, where the app is drawn under the system bars and Back is a gesture (read on
  2026-12-28: https://developer.android.com/about/versions/16/behavior-changes-16). A small
  screen needs no third phone: set Display size and Font size to the largest on phone A for one
  pass through the cash book and three other types. A tablet, if there is one: `whole-app.md`
  and two types.
- **The build** comes from the internal testing track (decision 41). If Google signs the released
  app, a file built on the computer cannot be installed over it. Never remove the app from a
  phone whose book is not signed in: the book would be lost.
- **TalkBack**, once, for `whole-app.md` and the cash book. Write down what cannot be reached
  or is read wrongly.
- **From Play Console**, into the top of `findings.md`: the version and date of the production
  release, its lowest Android version, the download size, the crash rate and the not-responding
  rate in Android vitals, and any warning shown. Play lowers an app's visibility above a crash
  rate of 1.09% of daily users, or 8% on one phone model (read on 2026-12-28:
  https://developer.android.com/topic/performance/vitals).
- **A fault** is one line in `findings.md`: the type, the phone, what was done, what happened,
  what was expected, and "stops me" or "annoys". A screenshot or a screen recording goes into
  the conversation that starts part b.

### 33.9 Part b: mending what was found

- Read `findings.md`. Order: lost or wrong data and crashes, then what stops a main action,
  then layout, then what annoys. See each fault happen in the web build or the picture run
  where that is possible; for one that only a phone shows, mend it by reading the code and give
  the user the exact steps to try again.
- Not mended here, and written as open in `CHANGELOG.md`: what needs a package or a new design;
  what TalkBack found, kept for Phase 47, but for a button that cannot be reached at all; and
  anything that would change the Expense Tracker beyond what its Help says it does, which is
  asked first (rule 1).
- Every line of `findings.md` ends as mended, open with the reason, or kept for a named phase.
  If one conversation is not enough, the hand-over gives the same start line again.
- The Open column of the table in `Prompt.md` is brought up to date for each type walked.

### Acceptance criteria

- [x] After a walkthrough ends or is skipped, Ctrl+I opens Cash In with no click before it, and
      a first run through the welcome into the walkthrough logs no error.
- [x] With a role changed to View only while the entry form is open, Save shows the message and
      `entries` has no new row. No path writes an entry or a transfer for a viewer.
- [x] At 360 px the Shop's bottom bar does not overflow for a viewer, and an invoice line shows
      a unit price of 1,250,000.00 in full. At 1280 x 700 with two invitations nothing overflows.
- [x] Help says sharing is by Gmail address or QR code. Settings and Help show the version of
      `pubspec.yaml`.
- [x] A push with a failing test publishes nothing, and the hand-over says how the run ended.
- [x] Decision 40 answered yes: a preview opens on the web with no request to another site. Answered
      no: the policy and its web page name unpkg.com.
- [x] `minSdk` is 24 in the project. The hand-over gives the 16 KB result for each native
      library, and the Android download before and after.
- [x] `docs/checklists/` holds the README, `whole-app.md`, the 17 type lists, `release.md` and
      `findings.md`, and each type's list has the amounts to type and the totals to expect.
- [x] Part b: every line of `findings.md` is marked, and nothing was mended by hiding an error.
- [x] But for the viewer rule of 33.2, the Expense Tracker and every other type behave as
      before, and existing tests pass unchanged except `viewer_test.dart` (rule 1).
