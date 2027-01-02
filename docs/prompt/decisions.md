# Decisions and your own steps

Read when a phase points here; not part of the standing rules.

## Decisions

Decisions 1 to 8 were made by the user on 2026-12-19. Decisions 9 to 14 were approved by the
user on 2026-12-20, each with its default. Decisions 15 to 19 were approved by the user on
2026-12-20, each with its default. Decisions 20 to 27, 29 and 30 were made by the user on
2026-12-24; 20, 23, 25, 26, 27 and 29 with their defaults. Decision 28 is a list to choose from
and holds up nothing. Decision 31 was made by the user on 2026-12-25. Decision 32 was approved
by the user the same day, with its default. Decisions 33 to 35 were made by the user on 2026-12-28;
35 with its default. Decisions 36 to 99 belong to phases 31 to 52, which were written on
2026-12-28. The user asked for 36 that day, answered 37, 38, 39 and 41 with their defaults on
2026-12-29, and 40 with its other choice, 42 to 46 with their defaults the same day, 47 to 64 with
theirs on 2026-12-30, 65 to 68 with theirs on 2026-12-31, and 69 to 71 and 83 to 86 with theirs on 2027-01-01; the others wait for an answer. Each has a default,
and it is enough to tick the decisions of one phase before that phase starts. A phase follows
them as written, and one that needs a decision is not started until it is ticked. To change one, edit it here before starting the phase it belongs to.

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

- [x] **36. The move to Flutter 3.50 (Phase 31).**
  Asked for by the user on 2026-12-28: the newest Flutter in place of 3.47.7, which the project
  had named since its publish file was written.
  Default: 3.50.4, the newest on that day. The Android build then needs Gradle 9.5.0, the
  Android Gradle plugin 9.3.1 and Kotlin 2.4.20; a trial that day built the app with them, a
  little smaller than before. The phones that can install the app stay the same.
  Other choices: stay on 3.47.7, which still works; Phase 32 then cannot be built.

- [x] **37. The notices about the Material library (Phase 31).**
  Flutter 3.50 marks its built-in Material and Cupertino libraries as deprecated: 235 files of
  the app import the first and one the second, so the code check prints 236 notices.
  Default: the libraries stay. `tool/analyze.sh` lets exactly these notices pass and fails on
  anything else, and the move to the packages `material_ui` and `cupertino_ui` is Phase 52,
  held until it is needed.
  Other choices: move in Phase 31, which touches 235 files and needs a bridge for the packages
  that have not moved (`fl_chart`, `printing`, `qr_flutter` and others), so more can go wrong in
  one step; or hide every deprecation notice in `analysis_options.yaml`, which is the least
  work and also hides the next one.

- [x] **38. WebAssembly is tested again, and the bar for keeping it (Phase 32).**
  Asked for by the user on 2026-12-28. It opens decision 11 again: Phase 15 left WebAssembly
  out because the build could not be split into parts, and Flutter 3.50 can split it. A trial
  that day: build against build it downloads 0.29 MB less and opens 2.1 s sooner on a slowed
  connection, but against what visitors get today it is a draw there, and it is only ahead on
  a fast connection (0.90 s against 1.35 s). It reaches people who use the web app in Chrome
  or Edge: about one install in ten is the web app.
  Default: it is switched on for Chrome and Edge only if, after the publish step, a first visit
  on the slowed connection reaches a usable ledger at least 1.0 s sooner than the JavaScript
  build of the same commit, downloads no more, nothing else is slower, everything works in
  both builds, and the user has tried it through the private switch and said yes. Otherwise it
  is left out again and the numbers are recorded.
  Other choices: a lower bar, "no slower than today"; an equal result then costs two web
  builds to check in every later phase. Or leave it out without testing.

- [x] **39. Safari and Firefox (Phase 32).**
  Flutter 3.50 serves WebAssembly to Chrome and Edge by default and keeps Safari (so every
  browser on an iPhone) and Firefox on JavaScript, although Safari 26.2 and Firefox 147 can
  run it.
  Default: they stay on JavaScript.
  Other choices: one or both are switched on later, after the user has tried the app there
  through the private switch.

- [x] **40. The PDF viewer files and the web app (Phase 33).**
  Default: no, as today. The first time a report preview is opened on the web, the app fetches
  the two files of the PDF viewer from another site, unpkg.com, so that first preview needs the
  internet. Nothing is added to the web app. The privacy policy does not name unpkg.com today,
  so with this choice the phase adds one line for it.
  Other choices: yes, the two files are kept with the web app. A preview then works offline and
  no other site is asked. It adds about 0.5 MB compressed for each web visitor, fetched in the
  background after the first screen. The Android download is the same either way.
  Answered on 2026-12-29: yes, the two files are kept with the web app.

- [x] **41. A release routine for every Android update (Phase 33).**
  Default: yes. Each update goes to Google Play's internal testing track first. The user
  updates a phone that holds the released app with a real book in it and walks one short list.
  Then it goes to production as a staged rollout: 20% for two days, then everyone, halted if a
  fault shows. The walk of Phase 33 is done on such a build.
  Other choices: straight to production as today, which is quicker and puts each update on
  every phone at once; or a closed test with more testers first, which takes longer.
  Answered on 2026-12-29: the default.

- [x] **42. Which crash report service (Phase 34).**
  Default: none, the app's own route. Errors of the Dart code on Android and on the web go to
  a new table in the cloud project the app already uses, as the install record does. Nothing
  is added to the Android download, no new company is named in the privacy policy, and the app
  itself builds every word that leaves. It does not see a crash below the Dart code or a
  screen that stops answering: those are read in Play Console, under Android vitals.
  Other choices: `firebase_crashlytics`: Android only, nothing from the web; it also sees
  crashes of the Android part; Google is already in the policy. It adds an estimated 0.5 to
  1 MB (from the size of its library files, not measured), the pin of `firebase_core` on 5.0.0
  must go up, and a session cannot try it. Or `sentry_flutter`: Android and the web in one
  place, with grouping and alerts; a new company in the policy; an estimated 1 to 2 MB (not
  measured); the limit of its free plan is not confirmed.
  Answered on 2026-12-29: the default.

- [x] **43. Crash reports and counts on or off at the start (Phase 34).**
  Default: on, with a switch in Settings to turn them off, as the install record works today.
  New installations are told in the Welcome. People who already use the app see one notice,
  once, with a Turn off button, and nothing new is sent before it.
  Other choices: off until the person agrees. Everyone is asked once, Yes or No. It is
  stricter, and far fewer installations will send anything, so the counts say less.
  Answered on 2026-12-29: the default.

- [x] **44. The list of counts (Phase 34).**
  Default: seven. The app version; the phone's language; signed in or not; whether something
  was written in the first run; which account types were opened; each walkthrough finished or
  skipped; whether a backup file was saved. Each is a value from a fixed list. None holds an
  amount, a number of entries, a name or a date.
  Phases 37 and 41 can each add one more, by their own decisions.
  Other choices: leave any of them out; or none at all, which leaves the phase with crash
  reports and Send feedback only.
  Answered on 2026-12-29: the default.

- [x] **45. The wording about what is sent (Phase 34).**
  Default: in the Welcome and in Help: "To count users and find faults, Cash Flow sends a
  random ID, your country, currency and device type, a few counts of how the app is used, and
  a crash report when something breaks. Never your name, amounts or entries. You can turn this
  off or delete it in Settings." The privacy policy says the same at more length, with the
  list of counts and what a crash report holds.
  Other choices: the user's own wording, given before the phase starts.
  Answered on 2026-12-29: the default.

- [x] **46. Where Send feedback goes (Phase 34).**
  Default: the person's own email app, to the two addresses the privacy policy already gives.
  No phone number is shown in the app.
  Other choices: also WhatsApp, to a number the user gives, which everyone who uses the app
  can then see; or leave the button out.
  Answered on 2026-12-29: the default.

- [x] **47. Android's own backup of the books (Phase 35).**
  When backup is on in a phone's settings, Android keeps a copy of an app's data in the person's
  own Google account (25 MB at most, the newest copy only) and puts it back when the app is
  installed again. The app has never said yes or no, so Android's rule applies today: on.
  Default: on, said openly and narrowed to the database: no settings, no photos. In the privacy
  policy the line "Until you sign in, your accounts and entries stay on your device." gets a
  second sentence: "If backup is on in your phone's settings, Android keeps a copy of them in
  your own Google account. The developer cannot see it." Tried on two phones, signed in and
  not, before it is released.
  Other choices: off. The policy line then stays true as written, and someone who is not signed
  in and loses the phone has only the backups they sent or exported. On some phones with
  Android 12 or later a move from the old phone to a new one may still copy the data.
  Answered on 2026-12-30: the default.

- [x] **48. How often the app backs up by itself, and how many it keeps (Phase 35).**
  Default: at most one a day, when the app is opened and the books have changed. The newest 7
  are kept, and apart from them the newest 3 made before an update and before a restore. They
  are in the app's private storage on a phone and in the browser's storage on the web: no
  permission is asked, and they go when the app is removed.
  Other choices: keep 3 (less storage, a shorter way back) or 30; or save them in a folder the
  person picks once, so that they survive removing the app, at the price of a question from
  Android and of files that any file manager shows.
  Answered on 2026-12-30: the default.

- [x] **49. Whether Undo replaces the question before one entry is deleted (Phase 35).**
  Default: the question "Delete this entry?" stays and Undo is added after it, so nothing
  changes in what people tap today.
  Other choices: Undo replaces the question for a single entry: one tap fewer, and a slip is
  put right with Undo. A transfer keeps its question, because it deletes in two accounts.
  Answered on 2026-12-30: the default.

- [x] **50. A password on a backup file (Phase 35).**
  Default: none. The file stays readable as today, the page says that anyone who has the file
  can read the books, and no package is added.
  Other choices: an optional password. It needs an encryption package, to be chosen and
  measured in a decision of its own, and a file whose password is forgotten opens for nobody.
  Answered on 2026-12-30: the default.

- [x] **51. The packages for the lock: `local_auth` and `crypto` (Phase 36).**
  Default: add `local_auth` (3.0.4 on 2026-12-28, published by flutter.dev), so that on Android
  a fingerprint, a face or the phone's own PIN opens the app. It changes the app's Android
  activity and launch theme and needs Android 7 or later. What it adds to the download has not
  been measured: the phase measures it first and asks if it is more than 0.5 MB. Also name
  `crypto` (by the Dart team) in `pubspec.yaml`, to keep the PIN as a hash: the app already
  carries it through other packages, so it adds nothing.
  Other choices: no `local_auth`, only the app's own PIN, on Android as on the web. Nothing is
  added and nothing in the Android project changes, but there is no fingerprint, and with the
  default of decision 52 only people who are signed in can then turn the lock on.
  Answered on 2026-12-30: the default.

- [x] **52. What happens when the PIN is forgotten (Phase 36).**
  Default: nothing is ever erased. The way back in is the phone's own lock (Android) or signing
  in with Google again with the same account. The lock can be turned on only where one of the
  two exists: someone who is not signed in, on the web or on a phone without a screen lock, is
  asked to sign in first. So a forgotten PIN can never cost a book that has no other copy.
  Other choices: also offer "Erase this device and start again" on the lock screen, so that
  everyone can use the lock. Then a forgotten PIN, or anyone who holds the phone, can destroy a
  book whose only other copy is a backup file that left the phone, if there is one. Or a
  recovery code shown once when the lock is turned on: it works offline and without signing
  in, but it is one more thing to lose and one more thing that opens the app.
  Answered on 2026-12-30: the default.

- [x] **53. Whether the lock is offered at the first start (Phase 36).**
  Default: no. The lock is off and is found in Settings; the first start stays as short as it
  is.
  Other choices: offer it once after the first entries, in a line that can be dismissed.
  Answered on 2026-12-30: the default.

- [x] **54. Whether hiding the app in recent apps may also block screenshots (Phase 36).**
  Default: the switch "Hide in recent apps" is off until the person turns it on. On Android 13
  and later it hides only that picture. On Android 12 and lower the only way also stops
  screenshots and screen recording of Cash Flow, and the switch says so.
  Other choices: never block screenshots, so the switch is shown only on Android 13 and later;
  or block them on every phone while the switch is on, which is one way for all phones and
  stops people sending a screenshot of their book.
  Answered on 2026-12-30: the default.

- [x] **55. Which changes part a makes to the cash book (Phase 37).**
  Default: all of them. (1) Picking an earlier note switches to Cash In or Cash Out when every
  earlier entry with that note went the other way, and says so with "Change back". (2) The
  usual amount of a note is a chip to tap, never filled by itself. (3) A row of up to six
  entries made often, to tap. (4) "Repeat" on an entry's details. (5) A question before saving
  a likely duplicate. (6) A question before saving an amount five times the usual or more.
  (7) The amount field takes a comma and Urdu, Arabic, Hindi and Bengali digits. (8) A filter
  on the home screen: Cash In only, Cash Out only, an amount range.
  Other choices: strike any of the eight by its number; what is struck is not built.
  Answered on 2026-12-30: the default.

- [x] **56. Where the quick line opens from (Phase 37).**
  Default: a small button at the right of Cash In and Cash Out on the cash book's home screen,
  which opens the line in a sheet.
  Other choices: a line always open above the two buttons (one tap fewer, but it takes height
  from the list on every phone); no quick line (part b is then the icon shortcuts only).
  Answered on 2026-12-30: the default.

- [x] **57. The words the quick line knows (Phase 37).**
  Default: a direction word counts only as the first word of the line. Cash In: in, received,
  got, mila, mili, aya. Cash Out: out, paid, spent, gave, diya, diye. Number words after a
  number: sau 100; hazar, hazaar, k 1,000; lakh, lac 100,000; crore, karor 10,000,000; and dedh
  1.5 and dhai 2.5 before one of them.
  Other choices: the user's own list (add or strike words); the same words in Urdu letters as
  well, written by the user; English words only.
  Answered on 2026-12-30: the default.

- [x] **58. Icon shortcuts and the package `quick_actions` (Phase 37).**
  Default: yes. A long press on the icon offers Cash In and Cash Out: on Android with the
  package `quick_actions` (far less than 0.1 MB, measured in the hand-over), in the installed
  web app with two lines in its manifest and no package. If Phase 34 built the anonymous
  counts, one more count says an entry was started from a shortcut.
  Other choices: the web only, with no package; yes without the count (the held home screen
  widget then has no number to wait on); no shortcuts.
  Answered on 2026-12-30: the default.

- [x] **59. How totals look when books hold different currencies (Phase 38).**
  Default: one line for each currency ("Rs 12,000" and "AED 300"), never added together, on
  Account summary and in the Total row of the PDF. No exchange rate anywhere.
  Other choices: total only the books in the open book's currency and say how many are left
  out; show no total at all when the currencies differ.
  Answered on 2026-12-30: the default.

- [x] **60. Whether a new install takes the first day of its week from its country (Phase 38).**
  Default: yes: Sunday in Pakistan, India, Bangladesh, Nepal, Indonesia and others, Saturday in
  Afghanistan, Iraq and Egypt, as the Unicode data says. An install that exists keeps Monday,
  or what the person chose.
  Other choices: no: Monday for every new install, as today.
  Answered on 2026-12-30: the default.

- [x] **61. Whether the entry form gets an optional category row (Phase 39).**
  Default: yes: one row under the note, never required, filled from what the same note had
  last time and cleared with one tap.
  Other choices: the row stays hidden until the person turns categories on for that book, on
  Insights; no row on the form, a category is given from an entry's details only. For either,
  section 39.2 is rewritten before the phase starts.
  Answered on 2026-12-30: the default.

- [x] **62. The starter list of categories (Phase 39).**
  Default: twelve: Food, Transport, Bills, Rent, Phone, Health, School, Clothes, Family,
  Charity, Work, Other. Each can be renamed or removed by the person.
  Other choices: the user's own list; six (Food, Transport, Bills, Health, Family, Other);
  none, so each person makes their own.
  Answered on 2026-12-30: the default.

- [x] **63. Where the money left of the monthly limit is shown (Phase 39).**
  Default: on a card at the top of Insights, and as one line under the period bar on the cash
  book's home screen. Both only in a book where a limit is set.
  Other choices: on Insights only, so the home screen never changes.
  Answered on 2026-12-30: the default.

- [x] **64. Whether a transfer between two books counts as spending on Insights (Phase 39).**
  Default: no. The four figures at the top, the monthly limit and the new sentences leave
  transfers out, as the lists under them already do. "Spent this month" gets smaller for
  someone who moved money to another book this month.
  Other choices: yes, as today: the four figures stay as they are, and the limit and the
  sentences count transfers too.
  Answered on 2026-12-30: the default.

- [x] **65. Whether the app is translated at all (Phases 40 to 43).**
  Default: yes. Phase 40 is then built in four conversations that touch most files of `lib/`
  and show nothing new: about 8,400 pieces of English move into translation files. From then
  on every later phase writes its texts there, in English, and each language that exists
  needs them translated before that phase reaches its readers in that language.
  Other choices: no. Phases 40 to 43 are not built, the app stays in English, and later
  phases keep writing their texts in the code. It can be taken up later at the same cost plus
  the texts added in between.
  Answered on 2026-12-31: the default.
  On 2027-01-01, with Phase 40 built, the user chose English only for now: Phases 41 to 43 are held.

- [x] **66. The package `flutter_localizations` (Phase 40).**
  It is inside the app already, brought by `go_router`; naming it in `pubspec.yaml` lets the
  app's own code use it.
  Default: yes. It is Flutter's own package, with the texts of Flutter's widgets (the date
  picker, Copy and Paste) in 82 languages and the rules for plurals. Its effect on the Android
  download is not known: part a of Phase 40 measures it with `tool/android_size.sh` before
  anything else is built, and stops and asks if it is more than 0.5 MB. On the web those
  texts are fetched only for a language other than English.
  Other choices: no package, the app's own table of texts. Nothing is added, but the date
  picker and the like stay in English in every language, and the plural rules of Arabic and
  the others must be written by hand.
  Answered on 2026-12-31: the default.

- [x] **67. The privacy policy in other languages (Phase 40).**
  Default: it stays in English, in the app and on the web page, in every language. One
  translated line above it says so. There is one text to keep true, and
  `test/privacy_policy_test.dart` guards it as today.
  Other choices: translated like Help and reviewed like every other text, with a line that the
  English text is the one that counts. Each change to the policy then needs every language
  before it ships. The web page that Google Play links to stays in English either way.
  Answered on 2026-12-31: the default.

- [x] **68. A text that a language does not have yet (Phase 40).**
  Default: it is shown in English, and each hand-over lists the texts every language still
  lacks. A new phase can ship without waiting for a translator, and a reader of Urdu sees an
  English line here and there until the next review.
  Other choices: the build fails until every language has every text. No mixed screens, but
  every phase after Phase 41 waits for each reviewer before it can ship to anyone.
  Answered on 2026-12-31: the default.

- [x] **69. Who writes and reviews Roman Urdu, and how much is read first (Phase 41).**
  Default: the session writes the draft from the agreed list of words. The user is the
  reviewer: reads every line of the cash book and of what all types share on a sheet (about
  1,100 lines), and for the other types looks at the pictures and corrects what reads wrong.
  The language is offered after that. A type nobody looked at stays in English.
  Other choices: a second reader the user names reads the sheet as well; or every line of
  every type is read before the language is offered (about 8,000 lines).
  Answered on 2027-01-01: the default.

- [x] **70. The list of money words in Roman Urdu (Phase 41).**
  Default: the list in section 41.1 of the phase file, with the user's corrections written
  into it before the conversation starts. It keeps Cash In, Cash Out, Balance, Entry, Report
  and Committee in English, and uses Khata, Udhaar, Raqam, Baqaya, Raseed, Kiraya, Tankhwah,
  Qist, Bachat, Gahak, "Maine diye" and "Maine liye". It also fixes one spelling for each word.
  Other choices: more Urdu words (Aamdani and Kharcha for the two buttons, Indraj for Entry),
  or more English ones. Any word can be changed on the list; changing one later means going
  through every text that uses it.
  Answered on 2027-01-01: the default, as the user left the choice to what is recommended. A row
  for Tomorrow was added to the list, because "kal" means yesterday and tomorrow.

- [x] **71. Hinglish, Hindi in Latin letters (Phase 41).**
  Default: not made now. India is served by Hindi in Phase 43.
  Other choices: yes, as a conversation of its own by the routine of Phase 41, with its own
  list of words and a reviewer who reads Hindi. Without that reviewer it is not built.
  Answered on 2027-01-01: the default.

- [ ] **72. The language of a new install in Pakistan (Phase 41).**
  Default: it starts in English, and the welcome popup offers English and Roman Urdu to tap.
  An install that exists is not switched and not interrupted: it finds Language in Settings.
  Other choices: a new install in Pakistan starts in Roman Urdu, with English one tap away in
  the popup. Or, in addition to either, installs that exist in Pakistan see one line on the
  home screen once, "Cash Flow ab Roman Urdu mein bhi", which they can close.

- [ ] **73. Counting how many people choose a language (Phase 41).**
  Default: not counted. The counts of Phase 34 hold the phone's language, not the one chosen
  in the app, so the user will not see how many people use Roman Urdu. Nothing new is sent and
  the privacy policy is not touched.
  Other choices: yes, the app's language becomes one more count beside those of Phase 34,
  whose cloud part is made ready for it. It needs one line in the privacy policy and on its
  web page, and the same in the Play Store form.

- [ ] **74. Papers and PDF reports in Urdu and Arabic (Phase 42).**
  Default: in English. A receipt, a paper or a report that is printed or shared as a PDF is
  written in English whatever the screen's language; the same report on screen is in the
  language. No font file, nothing added to the download.
  Other choices: the papers that are already shown as a page on screen (bus tickets and
  lists, the tailor's papers, instalment plans) go into the PDF as pictures in the language,
  with the phone's font and no font file; their text cannot be selected, and reports and the
  older receipts stay in English. Or a font file in the app for all PDFs: a Naskh font, about
  0.3 MB in the Android download. The PDF package joins Arabic letters by a fixed table and
  cannot write Nastaliq, so Urdu papers would be in the plain style.

- [ ] **75. The web app's font for Arabic letters (Phase 42).**
  Default: one font file, about 0.07 MB, is hosted with the web app. It is fetched only when a
  page shows Arabic letters, kept for use with no connection, and never part of the Android
  app. No other company is asked for it.
  Other choices: as today, Flutter fetches it from Google's font server the first time. That
  needs a connection at that moment, Urdu shows as boxes until it comes, and the privacy
  policy would have to name the request.

- [ ] **76. Digits in Urdu and Arabic (Phase 42).**
  Default: 0 to 9 everywhere, as banks and bills in Pakistan write amounts. Nothing is built.
  Other choices: a setting under Numbers for the Eastern Arabic digits, switched on at the
  start where the phone's country is one that uses them, such as Egypt or Iraq. Amounts,
  dates and what is typed must then all follow it, and papers too.

- [ ] **77. Who reviews Urdu and who reviews Arabic (Phase 42).**
  Default: Urdu is reviewed by the user, as Roman Urdu was. Arabic is not built until the
  user names someone who reads Arabic; parts a and b do not wait for it.
  Other choices: a second reader for Urdu; or Arabic built from a machine draft and offered
  with the word "Beta" beside it until a reader is found.

- [ ] **78. The order of the next languages, and a reviewer for each (Phase 43).**
  Default: Hindi, Bengali, then Indonesian, French, Spanish and Portuguese, then Pashto,
  Punjabi, Sindhi, Persian and Filipino by installs at that time. Each is one conversation
  and is started only when the user has named its reviewer.
  Other choices: any other order; or stop after Hindi and Bengali and look at the counts.

- [ ] **79. A language with no reviewer (Phase 43).**
  Default: it is not built.
  Other choices: built from a machine draft and offered with the word "Beta" beside its name
  until someone has read it. Only for Indonesian, French, Spanish and Portuguese, where
  machine drafts are best. A wrong word about money in front of a customer is the risk.

- [ ] **80. The web app's font for Hindi, Bengali and other new letters (Phase 43).**
  Default: as decided for Arabic letters in Phase 42: one file for each script, about 0.06 MB,
  hosted with the web app, fetched only when needed, never in the Android app.
  Other choices: as today, fetched from Google's font server on first need.

- [x] **81. Where Today lives (Phase 44).**
  Default: a page in the menu, the first row, for every account type, and found by the menu
  search. The app opens where it opens now, on the account it was left on, so nothing changes
  for people who keep only a cash book and the start is as fast as today.
  Other choices: Today is the first screen for people who have an account of a type that gives
  something due; people with cash books only still open the last cash book. It is seen more,
  and it changes what such people see first when they open the app.
  Answered on 2027-01-02: the default.

- [x] **82. A note at the end of the day (Phase 44).**
  Default: built, and off until the person turns it on in Settings. It says the day's totals at
  a time they pick, such as "Today: in 4,200, out 3,100". Nothing counts days in a row.
  Other choices: left out, which keeps the phase smaller; or on for everyone from the start,
  which sends a notification every evening to people who did not ask for one.
  Answered on 2027-01-02: the default. The same day the user also asked for a second note, to
  track your expenses: after three days without opening the app, on for everyone, and it can be
  turned off in Settings. Both are set by the phone itself, not sent by a server.

- [x] **83. Who sees and who changes an account's payment details (Phase 45).**
  Default: everyone the account is shared with sees them, because they are printed on its
  papers, and only the owner changes them. An editor who could change an account number could
  turn customers' payments to another bank account.
  Other choices: editors may change them too, which is less work for a business with a
  trusted helper; or viewers do not see them, and the papers a viewer prints carry none.
  Answered on 2027-01-01: the default.

- [x] **84. A line "Made with Cash Flow" on papers (Phase 45).**
  Bus tickets and the papers of Tailor and Instalment Plans already carry the Cash Flow mark
  and name at the top. Receipts, invoices, statements, booking papers and the shop receipt
  carry neither.
  Default: no line is added. The papers of a business stay as they are.
  Other choices: one small grey line at the foot of those papers, with a switch for each
  account to turn it off; it makes the app known to the customers of every business, and it
  changes papers that businesses already hand out.
  Answered on 2027-01-01: the default.

- [x] **85. A pay link and a code with the amount in it, for India (Phase 45).**
  Default: left out. The app prints only the business's own words and its own code, as they
  were given, and builds in no bank, wallet or country.
  Other choices: for a business in India, a UPI id on the page, from which the app makes a link
  and a code that carry the amount of the invoice. The app then makes something a bank app acts
  on, so a wrong id or amount is the app's mistake. The format is to check when the phase
  starts: https://developers.google.com/pay/india/api/android/in-app-payments
  Answered on 2027-01-01: the default.

- [x] **86. "Tell the customer" after a sale on credit or a loan given (Phase 45).**
  Default: left out. Send a reminder stays where it is today.
  Other choices: after saving, a button opens Send a reminder with a text such as "Hello
  Ahmed, 2,500 was added to your account at Ali Traders today. You now owe 7,300." The
  person still sends it by hand. It is a second conversation of the phase.
  Answered on 2027-01-01: the default.

- [ ] **87. An Excel file (.xlsx) as well as CSV (Phase 46).**
  Default: no. A CSV file opens in Excel, Google Sheets and LibreOffice.
  Other choices: yes, in a second conversation: one file with a sheet for each cash book,
  written by the app's own code, which needs yes to decision 88. The ready-made package `excel`
  cannot be used: its latest version, 4.0.6, asks for older versions of `archive` and `xml`
  than the ones the PDF package needs (https://pub.dev/packages/excel, read on 2026-12-28).

- [ ] **88. Naming the package `archive` in `pubspec.yaml` (Phase 46).**
  It is already inside the app, at version 4.5.2, because the PDF package and the image package
  bring it. Naming it lets the app's own code make a zip file. Nothing new should be downloaded;
  the phase measures the Android download before and after, as rule 14 asks.
  Default: yes. "Export everything" then saves one zip: the backup file, a CSV for every table,
  and a note that says what each file holds.
  Other choices: no. Then there is no zip and no Excel file; the backup file is the one file
  with everything, and Help explains how to read it.

- [ ] **89. Flutter's own accessibility checks as tests (Phase 47).**
  Rule 9 allows no screen test but the picture run. Flutter has ready checks for tap sizes,
  spoken names and contrast, and they are screen tests.
  Default: no exception. What a screen reader meets is written out beside each picture by the
  picture run and read by a session, and the user tries the app on a phone with TalkBack.
  Other choices: a narrow exception, one test file that runs these checks on five screens (the
  cash book, the entry form, the menu, Settings and Help), light and dark. It notices a button
  that loses its name in a later phase without anyone looking. They would be the first screen
  tests that every later phase has to keep passing.

- [ ] **90. Changes to colour for contrast (Phase 47).**
  Measured on 2026-12-28, in the light theme: grey text on the page background is 4.24 to 1 and
  the hint in an empty field 2.68 to 1, where 4.5 is wanted. White on the Cash In button is
  3.30 to 1 and on Cash Out 4.23 to 1, where 3 is enough for large text. The dark theme passes.
  Default: the smallest change. The two greys of the light theme go just dark enough. The Cash
  In and Cash Out buttons keep their colours and their labels: bold at 17 they are large text
  by Flutter's count (bold from 14), though not by the web standard's (bold from about 18.7).
  The chosen chip on the entry form becomes bold.
  Other choices: also raise the two labels from 17 to 19, which meets the web standard as well
  and makes the words on the buttons a little larger; or one shade darker for the buttons
  (`#15803D` gives 5.02 to 1), which passes every count and makes them less bright; or change
  nothing and only list the numbers.

- [ ] **91. The screen reader layer on the web, on from the start (Phase 47).**
  On the web Flutter builds this layer only after a hidden button is pressed. Building it for
  everyone costs time at the start and while scrolling.
  Default: on from the start only if the measurement shows that, on the slowed connection, a
  first and a repeat visit are ready no more than a tenth later, and that adding 40 entries and
  scrolling gives no more than a tenth more slow frames. Otherwise it stays off.
  Other choices: on whatever it costs, so that a person with a screen reader never has to find
  the hidden button; or never on from the start.

- [ ] **92. Asking for ratings (Phase 48).**
  Default: a row "Rate Cash Flow" in Help on Android that opens the app's page on Google Play.
  No package, and nobody is asked who did not tap.
  Other choices: Google's own rating card with the package `in_app_review`, asked for once
  after the tenth entry and at most once for each version. More people would rate. It is one
  more package (size not known; measured first, asked again over 0.5 MB), and Google decides
  how often the card really shows. Or no row and no asking at all.

- [ ] **93. Whether to sell "no ads" at all, and the price (Phase 49).**
  Default: once the phase is taken up, one purchase, paid once and never a subscription, at a
  price the user names for each country and keeps low for Pakistan and India. Nothing that is
  free today moves behind payment.
  Other choices: sell nothing and drop the phase. The ads stay for everyone, with the gambling
  and loan categories blocked in AdMob.

- [ ] **94. The package `in_app_purchase` (Phase 49).**
  Default: added. It is Flutter's own package for payments through Google Play (3.3.2 on
  2026-12-28), and nothing can be sold inside the app without it. Its size is not known: it is
  measured first and asked again over 0.5 MB.
  Other choices: none that sells inside the app. Without it the phase is not built.

- [ ] **95. The package `home_widget` and native code (Phase 50).**
  Default: added (0.11.0 on 2026-12-28). It carries numbers from the app to a widget. The
  widget itself is Kotlin and a layout file, which must be kept working with each new Android
  level. Its size is not known: it is measured first and asked again over 0.5 MB.
  Other choices: write the small bridge by hand in `MainActivity.kt`, with no package and more
  native code of the app's own to keep; or drop the phase and stay with the icon shortcuts of
  Phase 37.

- [ ] **96. Amounts on the home screen (Phase 50).**
  Default: a fresh widget shows the book's name and the two buttons only. Today's in and out
  appear only after the person switches them on in Settings. A balance never shows. The lock
  and "Hide amounts" always win.
  Other choices: the person may switch on the balance too; or the widget never shows an amount.

- [ ] **97. The package `speech_to_text` and a microphone permission (Phase 51).**
  Default: both, once the user's test has passed. The microphone is asked for only after a tap
  on the button and a note which says that the phone's speech service may send the sound to
  its maker. The package (7.5.0 on 2026-12-28) uses the phone's own recogniser and brings no
  model. Its size is not known: it is measured first and asked again over 0.5 MB. The app's
  page on Google Play would then list the microphone among its permissions.
  Other choices: no permission and no phase. People keep using the microphone on their
  keyboard, which needs nothing from the app.

- [ ] **98. Hearing an amount aloud (Phase 51).**
  Default: left out. After Phase 47 a screen reader speaks every amount, and a voice of the
  app's own needs a second package.
  Other choices: a speaker button on a row and on the balance, with a text-to-speech package
  that is chosen and measured when the phase starts.

- [ ] **99. The packages `material_ui` and `cupertino_ui` (Phase 52).**
  Default: both are named in `pubspec.yaml` at the exact versions the lock file holds. They are
  in the app already, brought by `go_router`, so naming them adds no package to the download;
  until every other package has moved, some widgets are in the app twice, and the phase
  measures what that costs.
  Other choices: stay on the built-in libraries until Flutter names the release that removes
  them.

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

Approved on 2026-12-30 and added in Phase 37.

- `quick_actions`: Cash In and Cash Out on a long press of the Android icon (decision 58).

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
  numbers and email addresses, their identity card numbers (Phases 23, 24 and 26), their
  addresses (Phase 26), and the bank or wallet details of the person who uses the app (Phase 45).
- At the end, merge the `account-types` branch into `main` and push `main`. That push publishes
  the web app. The agent only ever pushes `account-types`.
- Build and upload the Android release from `main` after the merge.
- To try the work on a real phone before the release, build an APK from `account-types`
  yourself; that build shows the account types, the released one does not.
- After Phase 15, install that APK beside the released app on the same phone and compare how
  fast each starts and scrolls: a cloud session has no phone to measure on.
