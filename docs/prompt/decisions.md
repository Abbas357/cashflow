# Decisions and your own steps

Read when a phase points here; not part of the standing rules.

## Decisions

Decisions 1 to 8 were made by the user on 2026-12-19. Decisions 9 to 14 were approved by the
user on 2026-12-20, each with its default. Decisions 15 to 19 are waiting for the user's yes:
a phase that needs one is not started until it is ticked. A phase follows them as written. To
change one, edit it here before starting the phase it belongs to.

- [x] **1. The list of previous notes (Phase 1).**
  Not stored as its own table. Each note is already saved inside its entry, and entries already
  sync to Supabase. The list shown in the Notes field is worked out on the device from the
  account's entries.

- [x] **2. The logo as SVG (Phase 2).**
  "All logs appear convert svg" means the logos. The logo is redrawn as a close flat SVG, not a
  pixel-exact copy. The user sees it beside the original before it is used, and can reject it.

- [x] **3. Picking from contacts (Phase 4 onwards).**
  The phone's own contact picker. The app receives only the one person tapped, so it needs no
  contacts permission and no new Play Store declaration.

- [x] **4. Emails to the other person (Phase 4).**
  No automatic emails. Nothing is sent by email from a server, and no Gmail or other mail
  account is set up. The "Send a reminder" button (WhatsApp, text message, the phone's own
  email app, or copy) is how the other person is reached by hand.

- [x] **5. What the other person sees (Phase 4).**
  A push notification only, and only when the email entered for them belongs to a Cash Flow
  user. The debt does not appear inside their own app.

- [x] **6. Order of the account types.**
  The order in `Prompt.md`. Phases 6 to 13 can be reordered at any time.

- [x] **7. How SVG is drawn inside the app (Phases 2 and 3).**
  With the `flutter_svg` package. The logo and the eleven account type icons are `.svg` files
  in `assets/`.

- [x] **8. Types that are not built yet, and the release.**
  On the `account-types` branch the Add account grid shows all eleven types, with the unbuilt
  ones dimmed and marked "Soon". The released app (the APK and the live web app, built from
  `main`) shows no account types at all until the end: `account-types` is merged into `main`
  once, by the user, after the last phase is Done.

- [x] **9. How many comments go (Phase 14).**
  Comments do not make the app smaller: the compiler drops them, so the APK and the web
  download stay the same size. Removing them only makes the source leaner.
  Default: remove them, but keep a one-line comment where it records a trap, a reason the code
  cannot show, or a business rule. Every conversation with the agent starts with no memory, and
  those lines are what stop it from repeating a mistake that was already fixed once.
  The other choice: remove every comment, keeping only the three `// ignore:` lines.

- [x] **10. The file that draws screens as pictures (Phase 14).**
  `test/screenshots_test.dart` (1,962 lines) is not a test: it is how a cloud session looks at
  a screen, and it is never part of the app.
  Default: keep it. Phases 16 to 18 are checked with it.
  The other choice: delete it, and every screen is checked only in a headless browser, which
  is slower and covers fewer screens.

- [x] **11. A WebAssembly build of the web app (Phase 15).**
  Default: try it, measure it, and keep it only if everything works in it and it starts
  faster. Otherwise leave it out and report why.

- [x] **12. SVG compiled when the app is built (Phase 15).**
  Takes the SVG reader (about 0.12 MB) out of the web download. It needs `vector_graphics` as
  a direct package and `vector_graphics_compiler` as a build-time one; both are already in the
  project through `flutter_svg`, so nothing new is downloaded.
  Default: yes.

- [x] **13. The closed sidebar on a computer (Phase 16).**
  Default: closed, it stays as a narrow rail of icons with the logo at its top, and the
  pointer over the logo shows the button that opens it (as in ChatGPT and YouTube).
  The other choice: closed, it is gone altogether, and the button stands in the page's top bar.

- [x] **14. Reports for each account type (Phases 17 and 18).**
  Today only cash books have reports. The lists are in the two phase files: ten reports for the
  personal types and thirteen for the business types.
  Default: build them as listed, personal types first.
  Other choices: strike any report from the lists before its phase starts; or skip both phases,
  and then the menu shows Reports only for cash books.

- [ ] **15. A third round: four more account types (Phases 19 to 22).**
  Chosen by the user on 2026-12-20 from a list of suggestions: Invoices, Grocery and Ration,
  Bookings and Rentals, and Clinic. Each is one phase and one new type.
  Default: build them in that order.
  Other choices: another order (each needs only what is built today); or strike one before its
  phase starts.

- [ ] **16. Money received in the new business types and the cash book (Phases 19, 21, 22).**
  Default: each type keeps its own payments, as Rent and Fee Collection do, and a payment has
  a tick "Also record in a cash book" that writes one Cash In line in a cash book the person
  picks, the way paying a bill can write a Cash Out line. Off unless ticked.
  Other choices: no tick at all; or always write the line.

- [ ] **17. Tax and numbers on invoices (Phase 19).**
  Default: one optional tax percent for the whole invoice, worked out after the discount, and
  nothing about any country's tax law. Numbers run per account with an optional prefix, and a
  cancelled invoice keeps its number.
  Other choices: a tax percent on each line; or no tax at all.

- [ ] **18. Prices and the cash book in Grocery and Ration (Phase 20).**
  Default: prices are typed by the person, since no price list is fetched from anywhere, and a
  shopping trip has the tick "Also record as Cash Out", off unless ticked.
  The other choice: no link to a cash book.

- [ ] **19. What a Clinic account stores about a patient (Phase 22).**
  Default: money only. A patient is a name, a phone number and an optional age, with the dates,
  services and amounts of their visits. No diagnosis, prescription or test result, because
  health details are a far more sensitive kind of data, for the Play Store form and for the
  people themselves.
  The other choice: a free note on each visit. It would hold health details, and the privacy
  policy and the Play Store data safety form would have to say so.

## Approved packages

Already added to `pubspec.yaml` on 2026-12-19; both are pure Dart, with no Android or iOS code.
Any other new package still needs the user's yes (rule 13).

- `flutter_svg`: draws the SVG logo and account type icons (Phases 2 and 3).
- `timezone`: needed to set reminders for later on the phone (Phase 4).

## What you do yourself

The agent cannot do these; each phase's hand-over says which apply.

- Set up the cloud environment once, if phases run in the cloud (`Prompt.md`, "Running it in
  the cloud").
- After a phase that ran in the cloud, pull `account-types` on your computer and try it in the
  local web server: a cloud session cannot show you the running app.
- Run the phase's new SQL migration in Supabase (phases 3 to 13 and 19 to 22 each add one; the
  others add none). They can all be run at the end, before the merge: the app works without them.
- Deploy the new Edge Function that Phase 4 adds for push notifications to the other person.
  It uses the Firebase secret that is already set.
- Update the Play Store data safety form before the release, for other people's names, phone
  numbers and email addresses.
- At the end, merge the `account-types` branch into `main` and push `main`. That push publishes
  the web app. The agent only ever pushes `account-types`.
- Build and upload the Android release from `main` after the merge.
- To try the work on a real phone before the release, build an APK from `account-types`
  yourself; that build shows the account types, the released one does not.
- After Phase 15, install that APK beside the released app on the same phone and compare how
  fast each starts and scrolls: a cloud session has no phone to measure on.
