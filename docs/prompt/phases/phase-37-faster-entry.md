# Phase 37: Faster entry in the cash book

Goal: the entry people make every day takes fewer taps and less typing. The app remembers what
a note usually means, warns before a likely mistake, reads a line such as "500 petrol", and
opens Cash In or Cash Out from its icon.

Proposed on 2026-12-28 and asked for by the user the same day. Decisions 55 (the changes of part
a, one by one), 56 (where the quick line is), 57 (the words it knows) and 58 (the icon shortcuts
and their package) apply: see "Decisions" in `decisions.md`. A change that is struck in decision
55 is not built. No table, no migration and no new local database version: `entries` is only
read. Everything is worked out on the device from the person's own entries by fixed rules, with
no model and no network, as decision 1 already asks for the list of earlier notes. It reuses
`NoteField` and `matchNotes` of Phase 1 and the Undo of Phase 35, which is not built again.

This phase touches the Expense Tracker, and with it a Shop's Cash book tab, which is the same
`HomePage` and the same `EntryFormPage`. Rule 1 allows what is named here and nothing more: the
entry form (37.2, 37.4, 37.5), one button on an entry's details (37.3), a filter on the home
screen (37.6), the quick line (37.7) and the icon shortcuts (37.8). An entry saved by any of
them is the same row the form writes today. A viewer sees none of it
(`LedgerController.canEdit`). The walkthrough (`expenseGuide`) and its `Spot` keys stay.

### Parts

Part a is sections 37.1 to 37.6: the form, Repeat, the two warnings, the amount field and the
filter. Part b is 37.7 and 37.8: the quick line and the icon shortcuts. 37.9, 37.10 and the
acceptance list belong to both. Each part is one conversation and ends with its own hand-over.
The line that starts part b:
`Implement docs/prompt/phases/phase-37-faster-entry.md, part b`

### 37.1 What a note usually means

- New plain functions in `lib/state/`, with no widgets, as `Analytics` is. They take a book's
  entries (`LedgerController.allEntries`) and give, for a note, its usual direction and its
  usual amount. Nothing is stored (decision 1).
- Two notes are the same when they match with capitals and outer spaces ignored. Transfers
  (`transferId` set) and entries with no note are left out.
- Usual direction: the direction of most of the note's entries. A tie goes to the latest.
- Usual amount: among the note's last ten entries in that direction, the amount saved most
  often. When no amount is there twice, the latest.
- Trap: a book can hold many thousands of entries. Work it out once when a form opens, in one
  pass, never on each key. `LedgerRepository.noteSuggestions` keeps feeding the list of notes.
- Phase 39 adds the category to this memory, and Phase 46 calls the duplicate rule of 37.4.

### 37.2 The entry form

Today `NoteField` fills the note only (`_pick`), and the form opens with the amount in focus.

- **The direction follows the note.** When a note is picked from the list, and every earlier
  entry with that note went the other way, and there are at least two of them, the form
  switches through `_setType` and says under the two chips: "Changed to Cash In, as before for
  Salary." with **Change back**. Not when the person has already tapped Cash In or Cash Out in
  this form, and not when an entry is being edited.
- **The usual amount, one tap.** While the amount is empty and the note is one the book knows,
  a chip under the amount field says "Rs 500, as usual". A tap fills the amount. Nothing fills
  by itself: a fill that is hard to refuse is what people complain of in other apps.
- **Entries made often.** On a new entry, one row that scrolls sideways, between the two chips
  and the amount, with up to six chips such as "Petrol 500". Rule: the same note and the same
  amount, in the form's direction, saved at least three times in the last 90 days; most often
  first, then the latest. A tap fills amount and note and never saves. With nothing to offer
  the row is absent, so the form of an empty book, and the walkthrough, look as today.
- Traps: in a routed form `_setType` also changes the address, so use it. The draft
  (`SettingsController.entryDraft`) keeps what a chip filled, like typed text.

### 37.3 Repeat

- `_Actions` in `lib/ui/entry/entry_details.dart` shows **Delete** and **Edit**. **Repeat**
  joins them. It opens `EntryFormPage` as a new entry with the direction, amount and note of
  that entry, the date and time of now and no photo. Nothing is saved until the person saves.
- Not offered for a transfer, for a line written by a Shop ("Written by ..."), to a viewer or
  in the read only sheet (`readOnly`).
- Trap: `EntryFormPage(entry:)` means "edit this entry". Repeat needs its own way to hand over
  starting values, or it would change the old entry.

### 37.4 Two warnings before saving

Plain functions beside those of 37.1, with tests. The form asks them in `_save`. At most one
question for one save, the duplicate first. Each has **Save anyway**.

- **Likely duplicate.** For a new entry only. Another entry of the book has the same direction,
  the same amount, the same day and the same note (capitals and outer spaces ignored; two
  empty notes are the same). The question: "Already saved? Cash Out of Rs 500 for Petrol is
  already there on 28 Dec 2026." with **Save anyway** and **Do not save**. No question when the
  form was opened by Repeat, and none for a habit: when that same entry already stood twice on
  one earlier day, as with a fare paid morning and evening.
- **Far above the usual.** For a new entry and for a changed amount. The note has at least
  three earlier entries in that direction, and the amount is five times the middle value of
  the last ten, or more. The question: "Rs 5,000 for Petrol? It is usually about Rs 500." with
  **Save anyway** and **Change the amount**. This is what catches a zero too many.

### 37.5 The amount field

Today the field lets through only 0 to 9, the dot and the signs of a sum: a comma, or a digit
of an Urdu, Arabic, Hindi or Bengali keyboard, does not appear at all. And `evaluateExpression`
drops every comma, so "1,5" would be read as 15.

- The digits U+0660 to U+0669 (Arabic), U+06F0 to U+06F9 (Urdu and Persian), U+0966 to U+096F
  (Hindi) and U+09E6 to U+09EF (Bengali) turn into 0 to 9 as they are typed. U+066B is the
  decimal mark and U+066C is dropped.
- A comma is let through. One comma with one or two digits after it, in a number with no dot,
  is the decimal mark: "12,5" is 12.5. Any other comma groups digits and is dropped, as today:
  "1,500" is 1500 and "1,50,000" is 150000. Dots before a last comma group too: "1.250,50" is
  1250.50. A dot alone stays the decimal mark, as today. Each number of a sum is read this way.
- The line "= ..." under the field shows how the text was read whenever it is not a plain
  number. Today it shows for a sum only.
- This is a new function beside `evaluateExpression` in `lib/core/utils/calculator.dart`, used
  by the entry form and the quick line. `evaluateExpression` itself is not changed: about 35
  other forms call it and keep today's reading (rule 1).

### 37.6 A filter on the home screen

All transactions already has "In only" and "Out only"; it is not changed. The cash book's own
screen has a search and a sort only.

- In the three dot menu (`_MoreMenu` in `lib/ui/home/home_page.dart`): pills **All**, **Cash
  In**, **Cash Out**, made like `_SortChoice`, and **Amount range** with From and To, either
  of which may stay empty. The range includes both ends.
- While a filter is on, a line under `PeriodBar` names it with a way to clear it, for example
  "Cash Out only" and "Rs 500 to Rs 2,000". Without that line, entries would seem lost.
- `LedgerController.visible` applies it after the period and the search, and `visibleTotals`
  follow, as they follow a search. It rides in the address with the other view keys
  (`viewKeys`, `viewQuery`, `applyQuery`). It is not remembered once the app is closed.
- "Bal" on a row stays the true running balance. **Print** leaves the opening balance out, as
  it already does for a search (`ReportActions`), and names the filter beside the period.

### 37.7 The quick line (decisions 56 and 57)

One text field that makes an entry from a line such as "500 petrol", "in 2000 salary" or
"5 hazar kiraya". The keyboard's own microphone can fill it, like any text field.

- Where it opens from is decision 56. Its default: a small button at the right of Cash In
  and Cash Out in `CashBar`, which opens the line in a sheet. The top bar has no room left.
- The rules, in this order. The digits of 37.5 are read first. The line is cut at spaces. A
  direction word counts only as the first word, and is then taken out. The amount is the first
  number, times the number word that follows it, if one does. The rest is the note; when it
  matches an earlier note with capitals ignored, it takes that note's spelling.
- With no direction word, the direction is the note's usual one (37.1), else Cash Out.
- The words are decision 57. Its default: Cash In for `in`, `received`, `got`, `mila`,
  `mili`, `aya`; Cash Out for `out`, `paid`, `spent`, `gave`, `diya`, `diye`. Number words:
  `sau` 100; `hazar`, `hazaar`, `k` 1,000; `lakh`, `lac` 100,000; `crore`, `karor` 10,000,000;
  and `dedh` 1.5 and `dhai` 2.5 before one of them. So "dhai lakh" is 250,000.
- Under the field, before anything is saved, the reading shows as it will be saved: "Cash Out,
  Rs 5,000, kiraya". A tap on the direction flips it. A second number in the line is offered as
  a chip, in case it was the amount. **Save** or Enter saves and leaves the line open for the
  next one. A line with no number cannot be saved, and says "Type an amount, like 500 petrol".
- Both questions of 37.4 are asked. The saved message carries **Undo**, which is the delete that
  Phase 35 built, so the entry lands in "Recently deleted" like any other. Read Phase 35 in
  `CHANGELOG.md` for the names; no second undo is written here.
- An amount has to be digits. Whether a phone's microphone writes digits or words for an
  amount spoken in Urdu or Hindi is not known: the user tries it (37.9). Phase 51 builds on it.

### 37.8 Icon shortcuts (decision 58)

A long press on the app's icon offers **Cash In** and **Cash Out**.

- Android needs the package `quick_actions` (1.1.1 on 2026-12-28, by the Flutter team):
  https://pub.dev/packages/quick_actions . Its Android half is about 24 KB of source with no
  native library, so it should add far less than 0.1 MB; rule 14 asks for the measured size.
  It has no web half: it is set up on Android only, in `lib/boot.dart`, after the first screen.
- A shortcut opens `Routes.newEntry` in the open account when that is a cash book the person
  may write in; else in the first such cash book of their list, which becomes the open one;
  with none, the app opens as usual and says "There is no cash book to add to".
- Traps: the main activity stays `singleTask` (the Google sign in needs it), and the package's
  page warns about launch modes when a shortcut wakes an app that is already running, so try
  both a cold start and a running app. The app lock of Phase 36 comes first. Before the
  welcome popup is done (`onboarded`), a shortcut only opens the app.
- The web: `web/manifest.json` gets `shortcuts` with the two, each with an address that names
  no account, such as `account/open/cash-in`. `accountRedirect` already sends an unknown id to
  the open account and keeps the rest; it has to choose a cash book by the rule above. The
  installed app shows them in Chrome on Android (from 84) and on a computer (from 96), in Edge
  and in Safari on a Mac (17.4), not in Firefox and not on an iPhone:
  https://github.com/mdn/browser-compat-data/blob/main/manifests/webapp/shortcuts.json
- If Phase 34 built the anonymous counts, one is added: an entry form was opened from an icon
  shortcut, with no amount, note or account. The server takes it already (`shortcut`, Phase
  34), so no migration is needed. It follows Phase 34's rules and switch, and its line joins
  the list of counts in `lib/core/legal/privacy_policy.dart`, from which
  `web/privacy/index.html` is made. The held home screen widget waits on this count.

### 37.9 What the user does, and what a session cannot check

- Ticks decisions 55 to 58 before the phase starts.
- On a phone, after part a: types an amount with an Urdu or Arabic keyboard and with a comma;
  saves the same entry twice; saves a zero too many.
- On a phone, after part b: long presses the icon with the app closed and with it open, with
  the app lock on and off; speaks a line in Urdu and in English into the quick line and sends
  what the microphone wrote. Installs the web app in Chrome and long presses its icon.
- A session can do none of these: the hand-over lists them as not tried.
- The Play Store form changes only if the count of 37.8 is added, and then as Phase 34 wrote.

### 37.10 Tests

Few (rule 9), all on plain functions with numbers:

- the usual direction and amount of a note, with a tie and with transfers in the list;
- the duplicate rule (same day, another day, the habit) and the far above rule at 4 and 5 times;
- the amount reading: every example of 37.5, and the four kinds of digits;
- the quick line: every example of 37.7, a line with no number, and "income tax 500", which is
  Cash Out with the note "income tax", because "income" is not a direction word.

### Acceptance criteria

- [x] In a book where "Salary" was saved twice as Cash In, opening Cash Out and picking "Salary"
      switches to Cash In, says so, and **Change back** returns to Cash Out.
- [x] After "Petrol" at 500, 500 and 700, picking "Petrol" with an empty amount offers "Rs 500,
      as usual"; a tap fills 500; without a tap the amount stays empty.
- [x] "Petrol 500" saved three times in 90 days is a chip on a new Cash Out; a tap fills the
      form and saves nothing. An empty book shows no chip row.
- [x] **Repeat** on a Cash Out of 1,200 "Milk" opens a new Cash Out with 1,200, "Milk" and
      today's date; the old entry is unchanged; a transfer has no Repeat.
- [x] Saving Cash Out 500 "Petrol" twice on one day asks before the second; **Save anyway**
      saves it. Rs 5,000 for "Petrol", usually 500, asks; Rs 2,000 does not.
- [x] In the amount field "12,5" saves 12.5, "1,500" saves 1500, "1.250,50" saves 1250.50, and
      1250 typed in Urdu digits saves 1250.
- [x] With Cash Out only and Rs 500 to Rs 2,000, the list and the totals hold only those
      entries, the line under the period says so, and clearing it brings every entry back.
- [x] "5 hazar kiraya" saves Cash Out 5,000 "kiraya"; "in 2000 salary" saves Cash In 2,000
      "salary"; "500 petrol" saves Cash Out 500 with the note spelt as before, "Petrol".
- [ ] A long press on the Android icon shows Cash In and Cash Out; each opens the form in a
      cash book the person may write in. The installed web app in Chrome shows the same two.
- [x] Nothing is sent anywhere by 37.1 to 37.7, and all of it works with no network. The
      hand-over gives the Android download before and after (rule 14).
- [x] No table, row or total has changed. Every other form that takes an amount reads it as
      before, and the Expense Tracker and every type are otherwise unchanged (rule 1).
