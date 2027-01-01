# Phase 40: Move the words out of the code

Goal: every text the app shows comes from translation files, so that a language can be added
later without touching a screen. Nobody sees a change: the app reads in English, as before.

Proposed on 2026-12-28 and asked for by the user the same day. It helps nobody by itself: it is
the groundwork for Phases 41 to 43. Decisions 65 to 68 in `decisions.md` are ticked before it
starts; with "no" to 65 this phase and the three after it are not built. No table, no migration,
no new local database version. It comes after Phases 37 to 39, so that their texts move once.

It touches the Expense Tracker, and every other screen, in one way only: where a text stood in
the code, the code now asks for it by name. No wording, layout, order or behaviour changes.
Every test passes as it is; the only edits in `test/` are a frame that gives a screen the
app's texts, and what 40.5 names in `test/screenshots_test.dart`.

### Parts

Four parts, each one conversation with its own hand-over; the app works after each. Part a is
40.1 to 40.5 for its folders, parts b to d are 40.3 to 40.5 for theirs, part d ends with 40.6.

| Part | Moves | Pieces of text, about |
| --- | --- | --- |
| a | The frame of 40.2; `lib/app.dart`, `lib/boot.dart`, `lib/core/`; in `lib/ui/`: `widgets/`, `navigation/`, `home/`, `entry/`, `accounts/`, `settings/`, `welcome/`, `transfer/`, `activity/`, `backup/`, `sharing/`, `people/`, `dues/`, `guide/`, `reports/`, `legal/`; and what all types share in `lib/state/`, `lib/services/` and `lib/data/` | 1,100 |
| b | The personal types: `lib/ui/debt/`, `savings/`, `committee/`, `bills/` with the things to do, `group/`, `grocery/`; and Help, `lib/ui/help/` | 2,200 |
| c | `lib/ui/shop/`, `bus/`, `tailor/`, `rent/` | 2,450 |
| d | `lib/ui/fees/`, `staff/`, `invoices/`, `bookings/`, `clinic/`, `instalments/` | 2,400 |

A type moves whole: its folder, guide and reports, and the files that carry its name in
`lib/state/`, `lib/data/` and `lib/services/`. Parts a and b were built on 2026-12-31 and part c on
2027-01-01: the criterion about the try-out language is ticked, and the others are met for their
folders and wait for part d.
The line that starts part d:
`Implement docs/prompt/phases/phase-40-words-out-of-the-code.md, part d`

### 40.1 Where it stands

Counted by searching the code on 2026-12-28, before Phases 30 to 39, so rough. Count again.

- No translation system. `pubspec.yaml` has `intl`, for numbers and dates only. `lib/app.dart`
  names no language; the start-up shell in `lib/boot.dart` fixes English and left to right.
- About 8,400 pieces of English, about 5,500 different. About 1,700 hold a value such as a
  name or an amount. About 1,400 are made where there is no screen: the books in `lib/state/`,
  the refusals the repositories throw (`InvoiceLocked`), reminders and papers.
- 164 plurals written by hand (`n == 1 ? 'seat' : 'seats'`); `ordinal` in
  `lib/state/savings.dart` writes 1st, 2nd, 3rd; 17 labels are put in small letters to fit a
  sentence; 14 `DateFormat(` calls stand outside `Fmt`.
- 127 `label` fields hold an English word, most in enums (`AccountType`, `PayMethod`); what is
  saved is the enum's `name`. Long texts are `const` lists: 28 Help topics (`HelpTopic`), a
  guide for each type (`GuideStep`), the menu (`MenuItem`), the policy (`PolicySection`).
- Every PDF is written by the `pdf` package in Helvetica, the font built into the PDF format:
  the letters of Western Europe only. The package cannot use the phone's fonts. The papers
  shown through `openPaper` (bus tickets, the tailor's papers, those of instalment plans) go
  into the PDF as drawn pictures when a word has other letters (`Pdf.writes`, `PicturePdf`);
  the reports and the older receipts do not.

### 40.2 The frame

- Flutter's own generator (`flutter gen-l10n`), with `flutter_localizations` (decision 66)
  and the `intl` that is there. English is the language every other one is checked against.
  How the generator is run for several groups is settled first and written in `CHANGELOG.md`;
  a fresh clone must still build as `.github/workflows/pages.yml` builds today.
- Trap, since Flutter 3.50 (Phase 31): the classes of `flutter_localizations` that give the
  built-in Material widgets their texts are marked as deprecated, in favour of those in
  `material_ui`. While the app is on the built-in library they are the right ones: their
  notices join what `tool/analyze.sh` lets pass, or the generated files are left out of the
  check. From Flutter 3.50.2 the generator takes the classes of `material_ui` as soon as
  `pubspec.yaml` names that package, and the app's own widgets would then stay in English:
  it is not named before Phase 52. `go_router` brings `flutter_localizations` into the app
  already, so naming it downloads nothing new by itself.
- **Groups.** The texts are not one list. One group holds what the first screen and all types
  share, each account type has its own group named by its code, and Help has one. A type's
  group arrives with the type's part (`lib/ui/parts.dart`), so opening a cash book downloads
  no text of the Shop. `main.dart.js` was 4.64 MB (1.35 MB compressed) when Phase 27 was built
  and Phase 15 set its limit at 5.11 MB. Parts b to d add nothing to that file.
- **A language is a part too.** English is in the first download. Any other language is
  fetched as a part and kept by the service worker like the other parts
  (`tool/web_cache_bust.dart` lists them), so the choice works with no connection from the
  second visit on, and never needs a sign-in. On a phone every language is inside the app.
  Flutter's own texts (the date picker and the like) are taken only for a language other than
  English: in English the app keeps `DefaultMaterialLocalizations`, as today.
- **The measure (rule 14), before anything else moves.** Build the shared group with a second
  language, a copy of English under a made-up code that is never committed, and measure the
  Android download (`tool/android_size.sh`, Phase 30), `main.dart.js` and the language's part.
  `CHANGELOG.md` records what one language costs for each 1,000 texts, for Phases 41 to 43.
  If the frame alone adds more than 0.5 MB, stop and ask.
- **The choice.** `SettingsController` keeps the app's own code of the chosen language (`en`).
  One table in one new file gives for each code: its name written in itself, its texts, its
  direction, the language of Flutter's own widgets, the language of month and day names, and
  whether it is ready to be offered: Roman Urdu needs these apart (Phase 41). `lib/app.dart`
  and the start-up shell both read it, so the menu drawn before the app is up is in the right
  language; if a language's part cannot come, the app starts in English. A row Language under
  Appearance in `lib/ui/settings/settings_page.dart` shows only when there is more than one.
- **Where there is no screen.** A text made in `lib/state/`, `lib/services/`, a repository or
  `Fmt` reads the current texts from one place, set at start and when the language changes, as
  `SettingsController` sets `Fmt.currency`. Unset, it is English: the books' tests pass as is.

### 40.3 How a text is moved

- **Names.** A name starts with where the text is and ends with what it says:
  `entrySaveAndContinue`, `billDueInDays`. A word with one meaning on many screens has one
  name in the shared group (`save`). One English word with two meanings gets two names:
  "Left" is what is still to pay, and it is a side of a bus. Every text with a value, and
  every short text whose meaning depends on its place, gets a note for the translator.
- **Whole sentences.** A sentence is one text with its values inside, never glued from
  parts: "Its 3 tickets are listed then" is one text. No label is put in small letters to fit
  a sentence: the sentence gets its own words.
- **Plurals** use the generator's plural form with the count as a value, also where English
  needs two forms only: Arabic needs six. `ordinal` becomes a text with the day as a value.
- **Amounts and dates** go into a sentence already written by `Fmt`: how a number looks is
  the person's setting (Phase 38), not the language's. `Fmt` takes month and day names from
  the chosen language, and every `DateFormat(` call goes through it. A file name, a salary
  slip's number (`S-202612-AB12`) and any other code built from a date keeps English digits.
- **`const` lists** of texts (`HelpTopic`, `GuideStep`, `MenuItem`, the starter lists) become
  functions that take the texts. An enum's `label` becomes one too; its `name` is not touched.
- **English words used as signals.** Some code decides by an English word and would stop
  working in another language: `label == 'Total'` in `lib/ui/bus/bus_papers.dart` and
  `lib/services/bus_pdf.dart`, `payLabel == 'Pay out'` in `committee_home.dart`,
  `startsWith('Late')` in `tailor_home.dart` and `instalments_home.dart`. Each gets a real
  flag before its text moves. Search for the others.
- **Papers and reports.** A language in other letters will need a font file in the app or
  papers in English: Phase 42 decides, and nothing of that is built here. Left ready: what
  builds a paper or a report (`ReportDoc`, `ReportSection`, `MoneyReceipt`, `Sheet`) is given
  its texts, so that a paper can be built in a language other than the screen's.

### 40.4 What is never translated, and what is already saved

- Never: what people typed; the name Cash Flow; codes (a type's code in `account_types`, an
  enum's `name`, reminder keys such as `bills:`, report addresses, the numbers of receipts,
  invoices and tickets); keys of a keyboard (Ctrl+I); currency codes and signs, and for now
  the English names in `lib/core/utils/currencies.dart`; the page's own loading screen in
  `web/index.html`; the detail of an error that a package gives.
- **Notes the app writes into a cash book** ("Also record in a cash book", Transfer), such as
  `Salary: Ali, December 2026` from `StaffRepository`, `Transfer to Shop` from
  `LedgerRepository` and `Sale 12` from `lib/state/shop.dart`, are written once, in the
  language of that moment, and are then the person's own text. One saved before stays as
  saved: no row is rewritten (rule 1) and nothing translates it when it is shown.
- **Two saved words that the code reads back** stay as they are in the data and are
  translated only when shown: `You`, which `SettingsController.displayName` gives when no name
  is set and `LedgerRepository` saves with a member and with a change; and the note
  `Returned`, which `lib/ui/shop/customers_view.dart` looks for.
- **Starter lists** that become rows in a new account (`groceryStarter`, the garments of
  `lib/data/models/tailor_start.dart`) are written in the language of that moment.
- **Reminders waiting on a phone** are replaced when the language changes: the check of
  `Reminders` for a change also looks at the language. `Notifier`'s two channel names follow.
- **Pushes the server writes** (`supabase/functions/notify-changes` and `notify-debts`) are
  not touched and stay in English: the server does not know the language of the person who
  receives them, and telling it would be a new thing stored about a person.
- The privacy policy follows decision 67. By its default `lib/core/legal/privacy_policy.dart`
  and `web/privacy/index.html` stay as they are, in English; only the page's title moves.

### 40.5 How each part is checked

- **Pictures before and after.** Render the whole set of `test/screenshots_test.dart` at the
  commit before the part and after it, with the same flags, and compare them with a short new
  script in `tool/`. Every picture is the same to the pixel; one that differs is a mistake.
- **The picture file finds by the app's texts.** It presses buttons by their English words in
  about 270 places (`find.text('Cash Out')`). In each part the scenes of the folders that
  moved take the word from the translation files, and the file gets
  `--dart-define=LANG=<code>`, which draws every scene in that language, for Phases 41 to 43.
- **One check, in the way of `test/privacy_policy_test.dart`.** It fails when a language has a
  text or a value that English lacks or a plural without its last form, and when what the
  generator wrote no longer matches the files. It prints the texts a language still lacks;
  decision 68 says what becomes of those.
- Every part's hand-over gives `main.dart.js` and the Android download before and after. In a
  release web build, after one visit and with the network off, a cash book and one account of
  a type that moved both open.

### 40.6 The last sweep and the tests

- At the end of part d, search `lib/` once more for English in quotes. What is left goes on a
  list in the hand-over, each with its reason (a code, a key, a debug line).
- `rules.md` gets a rule: no text for people is written in the code; it goes into the
  translation files in English, with a note, and a phase lists its new texts in its
  hand-over. `README.md` says where the texts are and how one is added.
- Tests, few (rule 9): the check of 40.5; an install with no language saved, or with a code
  the app does not know, starts in English; a cash book note written before this phase by
  "Also record in a cash book" reads the same after it. No test for a screen.

### Acceptance criteria

- [ ] Part a's hand-over gives what the frame and one more language cost, on Android and on
      the web, and `main.dart.js` stays under 5.11 MB with each type's texts in its own part.
- [ ] After each part every picture of `test/screenshots_test.dart` is the same to the pixel
      as before it. After part d no text for people stands in the code but the list of 40.6.
- [x] With the try-out language of 40.2, choosing it changes the cash book at once, the choice
      is kept over a restart, and it works with the network off and without signing in.
- [x] "1 seat" and "3 seats", "the 3rd", and "Its 3 tickets are listed then" each come from
      one text with a number in it.
- [ ] A line with the note "Salary: Ali, December 2026" written before this phase shows that
      note unchanged, and a member saved as `You` is still shown as You.
- [ ] A reminder of 4,500 due from Ali that waited on the phone before the update still comes,
      with the same words. The check fails when a language has a value that English lacks.
- [ ] Nothing else changes: the Expense Tracker and every type look, sync, print and back up
      exactly as before (rule 1).
