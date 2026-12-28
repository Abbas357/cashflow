# Decisions and your own steps

Read when a phase points here; not part of the standing rules.

## Decisions

Decisions 1 to 8 were made by the user on 2026-12-19. Decisions 9 to 14 were approved by the
user on 2026-12-20, each with its default. Decisions 15 to 19 were approved by the user on
2026-12-20, each with its default. Decisions 20 to 27, 29 and 30 were made by the user on
2026-12-24; 20, 23, 25, 26, 27 and 29 with their defaults. Decision 28 is a list to choose from
and holds up nothing. Decision 31 was made by the user on 2026-12-25. Decision 32 was approved
by the user the same day, with its default. Decisions 33 to 35 were made by the user on 2026-12-28;
35 with its default. A phase follows them as
written, and one that needs a decision is not started until it is ticked. To change one, edit it here before starting the phase it belongs to.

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

- [x] **15. A third round: four more account types (Phases 19 to 22).**
  Chosen by the user on 2026-12-20 from a list of suggestions: Invoices, Grocery and Ration,
  Bookings and Rentals, and Clinic. Each is one phase and one new type.
  Default: build them in that order.
  Other choices: another order (each needs only what is built today); or strike one before its
  phase starts.

- [x] **16. Money received in the new business types and the cash book (Phases 19, 21, 22).**
  Default: each type keeps its own payments, as Rent and Fee Collection do, and a payment has
  a tick "Also record in a cash book" that writes one Cash In line in a cash book the person
  picks, the way paying a bill can write a Cash Out line. Off unless ticked.
  Other choices: no tick at all; or always write the line.

- [x] **17. Tax and numbers on invoices (Phase 19).**
  Default: one optional tax percent for the whole invoice, worked out after the discount, and
  nothing about any country's tax law. Numbers run per account with an optional prefix, and a
  cancelled invoice keeps its number.
  Other choices: a tax percent on each line; or no tax at all.

- [x] **18. Prices and the cash book in Grocery and Ration (Phase 20).**
  Default: prices are typed by the person, since no price list is fetched from anywhere, and a
  shopping trip has the tick "Also record as Cash Out", off unless ticked.
  The other choice: no link to a cash book.

- [x] **19. What a Clinic account stores about a patient (Phase 22).**
  Default: money only. A patient is a name, a phone number and an optional age, with the dates,
  services and amounts of their visits. No diagnosis, prescription or test result, because
  health details are a far more sensitive kind of data, for the Play Store form and for the
  people themselves.
  The other choice: a free note on each visit. It would hold health details, and the privacy
  policy and the Play Store data safety form would have to say so.

- [x] **20. A fourth round: four more account types (Phases 23 to 26).**
  Asked for by the user on 2026-12-24: Bus Fare, Tailor, Financial To-do and Instalment Plans.
  Each is one phase and one new type. Money received or paid in the last three follows decision
  16.
  Default: build them in that order.
  Other choices: another order (each needs only what is built today); another name for one; or
  strike one before its phase starts.

- [x] **21. How the seats look (Phase 23).**
  The user's choice: not a true 3D model. The seats look raised, and the bus reads like a heat
  map by their colours: green is available (every seat at first), orange is chosen or reserved
  and not confirmed, red is booked. The app draws them itself, in flat shades, so there is no
  new package and no gradient.

- [x] **22. Identity card numbers (Phases 23 and 24).**
  A new and sensitive kind of data for this app.
  Always optional, any country's number. It is kept only on the ticket or the
  customer, seen in full by the people the account is shared with, and printed in full only on
  the bus passenger list. A ticket shows the last four characters, because tickets are sent and
  forwarded on WhatsApp. No other paper, message or QR code has it. The privacy policy says
  so, and the Play Store data safety form needs a new line, which you add. Phase 26 follows the
  same, but for its agreement (decision 29).

- [x] **23. Man or woman on a bus seat (Phase 23).**
  Default: an optional mark. The seat shows it, and when a seat beside a woman on another
  ticket is being sold to a man, the app says so and lets the seller decide. It never refuses.
  Other choices: leave it out; or refuse such a sale.

- [x] **24. Sending a paper as a picture (Phases 23, 24 and 26).**
  Today the app shares a PDF or a text, and cannot share a picture. This needs one new package,
  `share_plus`: the phone's own share sheet, and the browser's where it has one. It asks for no
  permission. The user said yes to it: it is used for bus tickets, the tailor's papers and the
  papers of instalment plans.

- [x] **25. The photo of a bus (Phase 23).**
  Photos in this app stay on the phone that took them and cannot be added on the web, so a
  ticket made on another device would have no photo.
  Default: for a bus only, a small copy (at most 640 px wide, about 60 KB) is kept in the
  account, so it is on every device and on every ticket, and can be added on the web too. The
  privacy policy says so. A tailor's photo of a cloth stays on the phone, as other photos do.
  The other choice: the bus photo stays on the phone too.

- [x] **26. A bus trip and the cash book (Phase 23).**
  A line for every ticket would put hundreds of lines a day in the cash book.
  Default: one Cash In line for what the trip collected and one Cash Out line for its costs,
  written when the trip is closed, with the tick of decision 16. Off unless ticked.
  Other choices: a line for each ticket; or no link to a cash book.

- [x] **27. The figures that show where to measure (Phase 24).**
  Default: a man, a woman and a child, front and back, drawn plainly in fitted clothes and
  without a face. The words tailors in Pakistan use stand small beside the English, where the
  phone's country is Pakistan.
  Other choices: draw the garment laid flat in place of a body; or English words only.

- [ ] **28. The next types, to choose from.**
  Suggested on 2026-12-24, close to daily life, a shop or personal management. None is written
  as a phase yet. Name the ones you want, and their prompts are written for your approval.
  Instalments were chosen on 2026-12-24 and are Phase 26.
  Suggested next: Milk and Daily Deliveries, Wedding and Events, and Vehicle.

  Shop and work:

  - **Milk and Daily Deliveries**: milk, water bottles or newspapers: each customer's usual
    quantity a day, days off and extras, and the month's bill by itself.
  - **Repair Shop**: mobiles, appliances or motorbikes: a job card with a number, the fault, the
    parts, the estimate, ready, collected, and the balance.
  - **Piece Work**: workers paid by the piece (stitching, embroidery, packing): pieces a day,
    the rate, advances, and the week's pay. It would go well beside Tailor.
  - **Laundry**: clothes taken in with a tag, pieces, the ready day and the balance.
  - **Farm**: a crop's costs by field and season, the harvest sold, the account with the
    commission agent, and the profit per acre.

  Daily life and personal:

  - **Vehicle**: fuel and km per litre, oil and service by km or date, token and insurance
    dates, and what a km costs.
  - **Wedding and Events**: the budget by heading, advances to vendors, the guest list, and the
    gifts and cash received and given (salami, neota), so the same can be given back.
  - **Zakat and Charity**: what is owned, the zakat due on it at a nisab you type, and what was
    given to whom.
  - **Papers and Warranties**: things owned with their bill and the end of the warranty, and the
    dates an identity card, a passport or a licence runs out, with a reminder.

- [x] **29. Instalment plans (Phase 26).**
  Default: one account holds what I collect (goods I sold) and what I pay (goods I bought), with
  their totals apart. The person types the instalment price; the app works out no interest and
  adds no late charge by itself. The signed agreement shows the identity card numbers in full,
  because that is what it is for; no other paper of a plan does.
  Other choices: only what I collect; or a percent that the app adds to the cash price.
  Answered on 2026-12-24: the default.

- [x] **30. When the walkthrough starts by itself (Phase 27).**
  Asked for by the user on 2026-12-24: it starts by itself in a new account, with a Skip button.
  Default: in the first new account of each type on a device. Someone who opens a fifth cash
  book has seen it, and can start it from Help. It leads through a real first entry, which is
  kept. Accounts that exist already never start it.
  Other choices: in every new account, also of a type already seen; or an example entry that is
  taken away at the end.
  Answered on 2026-12-24: the default, only the first account of each type.

- [x] **31. How the videos look and sound (Phase 28).**
  Asked for by the user on 2026-12-25: a video for each account type, very clear, short, with a
  soft female voice and a slow pace, on the normal screens of the app (not the guided start), with
  every step, every feature and every report in a few words; they go on YouTube, and into the app
  in the phase after.
  Default: spoken in English, as the app is, by a computer voice that is free to use on YouTube
  (the one in the sample, Rent and Tenants); an upright picture (1080 x 1920), because these are
  phone screens and the words stay large on a phone; money in Rs.
  Other choices: Urdu, which needs another voice, found and approved first, and the words of the
  steps translated; or a wide picture (1920 x 1080), the usual shape on YouTube, where the
  phone's screen and its words are much smaller. YouTube shows an upright video under three
  minutes as a Short.
  Answered on 2026-12-25, after seeing the sample: the default, with the frame round what is
  spoken of red and a little bold, so that people notice it easily.
  Added by the user the same day: one general video more, in the same style, on the main screen of
  Cash Flow, the account types and the reports. And, after all were made: a little faster, about
  two minutes each (not strict), in a sweet, warm voice like "Sia" of ElevenLabs, in English. Sia
  herself needs an ElevenLabs account, and her voice is not copied from a recording, so the user
  chose "Voice 2" from twelve samples of free voices. Then: each video starts with a new account,
  its empty screen and the first entry, so that people see what their own shows, and none may get
  longer for it.

- [x] **32. How the videos play in the app (Phase 29).**
  Asked for by the user on 2026-12-25: they are on YouTube and shown inside the app.
  Default: the video plays on a page of the app, with YouTube's own player. For it `webview_flutter`
  and `web` are named in `pubspec.yaml`; both are in the app already, brought by other packages, so
  nothing is added to its size. It is offered on the empty screen of a new account and in Help, and
  starts only when it is pressed.
  Approved with its default on 2026-12-25.
  Other choices: the button opens YouTube itself, which needs no package but takes people out of
  the app; or the video also shows by itself the first time a new account opens, before the guided
  start.

- [x] **33. Fewer account types (Phase 30).**
  Asked for by the user on 2026-12-28, after the types were compared for overlap: Financial
  To-do is dropped as a type and its features go into Bills and Subscriptions, which is then
  called "Bills, To-do and Subscriptions"; and Project is removed, because it confuses people.
  It is the first phase of the next round, and it is not built in the conversation that wrote
  it.
  Default: as `phase-30-fewer-account-types.md` says. Bills and things to do keep their own
  tables and rules under the one account type, because a single model for both would mean
  rewriting rows (rule 1).

- [x] **34. A Project account that already exists (Phase 30).**
  Project has been in the app since 2026-12-19, so somebody may have one on a phone and never
  have signed in. On 2026-12-28 the cloud held one Project account, with nothing in it.
  Default: no new Project account can be made. One that exists opens and works as it does now.
  Its code is removed in a later phase, once the app can tell that none is left.
  Other choices: each Project account becomes a cash book of the same name on the device that
  opens it, every cost a Cash Out line and every client payment a Cash In line with its day and
  note, and the code is removed in Phase 30. The agreed price, the budget under headings and
  the price changes are then no longer shown, a phone on an older version goes on writing
  Project rows, and it cannot be undone. Or the code is removed and such an account opens to a
  notice: its rows stay in the database and are not shown. That one is not advised.
  Answered by the user on 2026-12-28: neither the default nor a cash book. Project is deleted
  completely in Phase 30, and an account of that type opens to a notice and can be deleted by
  its owner. The user thought the one Project account in the cloud was their own; it was, made
  on 2026-12-25 and already deleted, with nothing in it.

- [x] **35. A rule for the size of the app (Phase 30).**
  Asked for by the user on 2026-12-28: the app is to stay small.
  Default: rule 14 in `rules.md`: "**A small app.** The hand-over of every phase gives what an
  Android phone downloads, before and after, measured with `tool/android_size.sh`. A phase asks
  first before it adds more than 0.5 MB. No font file and no model is added without the user's
  yes: text in other scripts uses the phone's own fonts." Measured on 2026-12-28: about 21.3 MB.
  Approved with its default on 2026-12-28.
  Other choices: another limit; or no rule, and the size is measured only when asked.

## Approved packages

Already added to `pubspec.yaml` on 2026-12-19; both are pure Dart, with no Android or iOS code.
Any other new package still needs the user's yes (rule 13).

- `flutter_svg`: draws the SVG logo and account type icons (Phases 2 and 3).
- `timezone`: needed to set reminders for later on the phone (Phase 4).

Approved on 2026-12-24 and not added yet; it has Android and iOS code. The first phase that needs
it adds it.

- `share_plus`: sends a picture or a PDF through the phone's share sheet (decision 24).

Approved on 2026-12-25 and added in Phase 29. Other packages brought both before (decision 32).

- `webview_flutter` and `web`: the player of the how-to videos, on a phone and in the browser.

## What you do yourself

The agent cannot do these; each phase's hand-over says which apply.

- Set up the cloud environment once, if phases run in the cloud (`Prompt.md`, "Running it in
  the cloud").
- After a phase that ran in the cloud, pull `account-types` on your computer and try it in the
  local web server: a cloud session cannot show you the running app.
- Run the phase's new SQL migration in Supabase (phases 3 to 13 and 19 to 26 each add one; the
  others add none). They can all be run at the end, before the merge: the app works without them.
- Deploy the new Edge Function that Phase 4 adds for push notifications to the other person.
  It uses the Firebase secret that is already set.
- Update the Play Store data safety form before the release, for other people's names, phone
  numbers and email addresses, their identity card numbers (Phases 23, 24 and 26) and their
  addresses (Phase 26).
- At the end, merge the `account-types` branch into `main` and push `main`. That push publishes
  the web app. The agent only ever pushes `account-types`.
- Build and upload the Android release from `main` after the merge.
- To try the work on a real phone before the release, build an APK from `account-types`
  yourself; that build shows the account types, the released one does not.
- After Phase 15, install that APK beside the released app on the same phone and compare how
  fast each starts and scrolls: a cloud session has no phone to measure on.
