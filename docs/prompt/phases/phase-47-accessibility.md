# Phase 47: Usable by everyone: screen reader, large text and colour

Goal: every screen works for people who cannot see well, who cannot tell red from green, or who
need large text. Someone who sees nothing can add an entry and hear the balance.

Proposed on 2026-12-28 and asked for by the user the same day. Decisions 89 (checks as tests),
90 (colours) and 91 (the web) apply: see "Decisions" in `decisions.md`. No table, no migration,
no new local database version and no package. It starts from what the walk with TalkBack in
Phase 33 found (`CHANGELOG.md`), and it uses the translation files of Phase 40: a spoken name is
one whole sentence with placeholders, in every language shipped by then.

This phase touches the Expense Tracker. Rule 1 allows what is named here and nothing more: what
a screen reader says (47.3); tap areas that grow while what is drawn stays (47.3); the weight
of one label and two greys of the light theme (47.4); at large text only, things that stand
under one another in place of side by side (47.5). No amount, total, order or saved row changes.

### Parts

Part a is sections 47.1 to 47.6, part b is 47.7 (the other types); 47.8, 47.9 and the acceptance
list belong to both. Each part is one conversation and ends with its own hand-over. The line
that starts part b: `Implement docs/prompt/phases/phase-47-accessibility.md, part b`

### 47.1 Where it stands

Counted in `lib/` on 2026-12-28. Count again first: before and after go into `CHANGELOG.md`.

- **Spoken names.** 18 `Semantics` wrappers in 14 files, `ExcludeSemantics` twice,
  `BlockSemantics` once, `semanticLabel` or `semanticsLabel` 12 times. Of 203 icon buttons, 194
  have a `tooltip:`, which a screen reader reads, and so have all 30 `PopupMenuButton`s. The 124
  `InkWell`s and 4 `GestureDetector`s nearly all hold a text, read in loose pieces.
- **Amounts.** `AmountText` and `BalanceText` (`lib/ui/widgets/common.dart`) show a number in a
  colour; nothing says "in" or "out". `EntryTile` is read as the note, the time, "+500", "Bal 500".
- **Tap areas under 48.** The plus in `AccountTitle` (drawn at 24, tapped at 32, in
  `lib/ui/home/widgets/account_switcher.dart`); the top bar buttons of every account, 40
  (`CompactActions` in `account_actions.dart`); `MenuRow`, 40, and 36 without an icon
  (`lib/ui/navigation/app_menu.dart`); the rows of every three dot menu, 44 (`menuRowHeight`,
  used in 17 files); the arrows of `PeriodBar`; a cell of `MonthGrid`, 30 high and narrower.
- **Colour as the only sign.** In the cash book little is missing: a row has + or - and an
  arrow, totals have their words, a negative balance its minus. Charts have a legend in words
  (`LegendDot`), and `DueStatusPill` an icon and a word. Elsewhere:
  - `MonthGrid` (`lib/ui/dues/month_grid.dart`; Instalment Plans draws its own with
    `monthMarkColor`): paid and part paid differ by how full the cell is, but late, due and to
    come by colour alone, and the legend is coloured squares.
  - `MonthView` of Bills: paid, overdue and skipped are dots that differ by colour alone.
  - `SeatMap` (`lib/ui/bus/seat_map.dart`) has spoken names. By sight a free seat shows its
    number, a reserved one initials and a mark, a booked one initials alone.
- **Contrast** was never measured. Worked out on 2026-12-28 from the colours in
  `lib/core/theme/app_theme.dart`:

  | Text on its ground | Light theme | Dark theme |
  | --- | --- | --- |
  | Grey text (`muted`) on a card, and on the page | 4.61 and 4.24 | 6.95 and 7.78 |
  | The hint in an empty field | 2.68 | 4.64 |
  | White on the Cash In button, and on Cash Out | 3.30 and 4.23 | the same buttons |

- **Large text.** The phone's text size is followed everywhere: nothing clamps it. `lib/ui` has
  105 fixed `fontSize:` values and fixed heights round text. Amounts in `StatTile` and in the
  totals of `CashBar` shrink to fit. Only the walkthrough was looked at with text twice as large.
- **Recorded faults.** With the web's screen reader layer on, in the Instalment Plans form, the
  field being typed in was emptied when it scrolled out of sight, and the list of known names
  (`PersonNameField`, in 14 files) took the focus after one letter. In the WebAssembly build a
  form with a box of several lines (the note of an invoice) stops with "Cannot set property type of
  #<HTMLTextAreaElement>", a fault of Flutter's own (found 2027-01-01). In the walkthrough a screen
  reader reaches the rest of a form (`GuideLayer`). By keyboard the rail (`AppSidebar`) comes last.

### 47.2 The way to check

- Pictures cannot show what is spoken. The picture run (`test/screenshots_test.dart`, the one
  exception rule 9 has) writes beside each picture a text file of what a screen reader meets on
  that screen, in order: its spoken name, what it is (button, field, heading) and the size of
  its tap area, from Flutter's own tree (`tester.ensureSemantics()`). It fails nothing: it is
  read, as the pictures are looked at.
- Two more kinds of picture: at 360 x 640 with text twice as large, and in grey, which shows
  what is left of a screen when its colour is gone.
- With decision 89 ticked, and only then: Flutter's own checks (`meetsGuideline` with
  `androidTapTargetGuideline`, `labeledTapTargetGuideline` and `textContrastGuideline`; read in
  Flutter 3.47.7, to check again when the phase starts) run as tests on the cash book's main
  screen, the entry form, the menu, Settings and Help, light and dark.

### 47.3 The shared widgets, where one change reaches many screens

- `AmountText`, `BalanceText`: spoken with direction and currency, as "Cash in, Rs 1,200" and
  "Balance, minus Rs 300". One function beside `Fmt.money` builds the spoken amount. A minus is
  said as a word, and a short form from `Fmt.compact` (4.8L) is spoken as the whole number.
- `EntryTile` (the cash book and All transactions): one button, read as one line, such as "Cash
  in, Rs 500, Salary, 10:30 AM, balance Rs 5,400, edited". `EntryTypeIcon` is left out of it.
- `StatTile` and the totals of `CashBar`: the word and the amount are read together.
- `MoreRow` and `menuRowHeight`, `MenuRow`, the plus of `AccountTitle`, `CompactActions` and the
  arrows of `PeriodBar`: a tap area of 48 by 48, while what is drawn stays as it is. Trap: on
  a phone 320 px wide the top bar holds up to five such buttons, and `AccountTitle` gives way
  to them. Where 48 does not fit, they grow to 48 high and keep their width. The hand-over
  lists every tap area that stays under 48, and why.
- The 9 icon buttons without a `tooltip:` get one, the photo on an entry's page
  (`lib/ui/entry/entry_details.dart`) gets a name, and a heading is marked as one.
- `PersonNameField` and `NoteField`: the recorded faults are found again with the layer on,
  fixed, and tried in one form of each type that has people.
- `GuideLayer`: while a field is filled in, a screen reader reaches the box and that field
  only. `AppSidebar`: the rail comes before the page in the keyboard's order.

### 47.4 Contrast and colour

- Contrast is worked out, not judged by eye: a short script in `tool/` reads the colours of
  both themes from `app_theme.dart` and prints, for each text colour on each ground it stands
  on, the ratio of the WCAG formula. See-through colours are first laid on their ground.
- Wanted: 4.5 to 1 for text; 3 to 1 for large text and for an icon or mark that carries
  meaning. Flutter's own check counts text as large from 18, or from 14 when bold. The web
  standard is stricter, 24 px or about 18.7 px bold (to check when the phase starts):
  https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html
- The green palette stays, and so do the Cash In and Cash Out buttons, `#16A34A` and `#E53935`
  (rule 6). Their labels are bold at 17: large by Flutter's count, just under it by the web
  standard's. Decision 90 says what changes. Its default: in the light theme the grey of
  `muted` goes just dark enough for the page background, the hint in a field likewise, and the
  chosen chip on the entry form (white, 15, on the button colour) becomes bold.
- Anything else under its number is listed in the hand-over with the number, not changed.

### 47.5 Large text

- At 360 x 640 with text twice as large, no amount is cut off, covered or pushed off the
  screen: the cash book's main screen, the entry form, an entry's page, the menu, Settings,
  Help and the reports of a cash book. Tried with the amount 12,34,56,789.50.
- From a text size of 1.3 times, things that no longer fit side by side go under one another
  (the three totals of `CashBar`, a row of `StatTile`s). At the normal size nothing moves.
- A fixed height round a text becomes a least height. An amount never ends in three dots.

### 47.6 The screen reader layer on the web

- On the web Flutter builds no screen reader layer until its hidden button "Enable
  accessibility" is pressed (read in Flutter 3.47.7); nothing in the app switches it on. The
  layer costs time, so it is measured before it is on from the start
  (`SemanticsBinding.instance.ensureSemantics()`, web only): two release builds of one commit,
  with and without it, go through `tool/measure_start.mjs`, fast and slowed, first and repeat
  visit. For this the script learns to add 40 entries by keyboard (Ctrl+I, the amount,
  Ctrl+Enter), to scroll the list for five seconds and to count frames longer than 50 ms.
- Decision 91 gives the bar. Within it, the layer is on from the start. Outside it, it stays
  off, the hidden button stays the way in, and the numbers are reported.

### 47.7 Part b: the other types

- Each type is gone through with 47.2: its main screen, forms, panes and reports. Names, tap
  areas, large text and the grey pictures, as in 47.3 to 47.5. The Committee's wheel
  (`lib/ui/committee/draw_wheel.dart`) says in words what it shows.
- Colour never stands alone. Each state gets its own sign, letter or shape, and a legend shows
  the same one: the cells and the legend of `MonthGrid` and of the grid in Instalment Plans;
  the dots of `MonthView`; the seats and `SeatLegend` (decision 21 keeps green, orange and red;
  boarded keeps its tick, so booked takes another mark); stock levels in the Shop.
- A cell of `MonthGrid` cannot be 48 wide: the hand-over names where else its fact is read.

### 47.8 What the user does, and what a session cannot check

- A session cannot hear, so this is the proof. On an Android phone with TalkBack on (Settings,
  Accessibility): in a new cash book add Cash In 500 "Salary" and Cash Out 120 "Tea" without
  looking, and hear the balance, 380; open the menu and a report; then each type in use.
- The same phone with the largest font and display size, and with Developer options, Simulate
  colour space, set to Deuteranomaly and then to Monochromacy.
- On Windows, Chrome with the free screen reader NVDA. What is found goes to a session as a list.

### 47.9 Tests

Few (rule 9). An amount spoken wrongly is a wrong amount for someone who cannot see it:

- the spoken amount: in 1,200; out 1,200.50 with two decimals; a balance of minus 300 says
  "minus"; with no currency symbol; 4,78,940 with lakh grouping;
- with decision 89 ticked, the checks of 47.2, in one file. Without it, no screen test.

### Acceptance criteria

- [ ] The picture run writes what is spoken on every screen it draws, and no button, field or
      row of the cash book, the menu, Settings and Help is without a name in it.
- [ ] A cash book row is read as one line with "Cash in" or "Cash out", the amount with its
      currency, the note, the time and the balance.
- [ ] Every tap area in part a is at least 48 by 48, but for those listed with a reason.
- [ ] Both themes, by the script: text is at 4.5 to 1 or more and large text at 3 to 1, or the
      pair is listed with its number. The Cash In and Cash Out buttons are as bright as before.
- [ ] At 360 x 640 with text twice as large, 12,34,56,789.50 is whole on every screen of 47.5.
- [ ] In the grey pictures, in and out, the five marks of a month, the marks of a bill's day
      and the three kinds of seat can each be told apart.
- [ ] The web: the measured numbers are in `CHANGELOG.md`, the layer is on from the start only
      within the bar of decision 91, and the recorded faults are gone with it on.
- [ ] Tests cover the spoken amount. The hand-over gives the Android download before and after.
- [ ] At the normal text size nothing has moved, and no amount, total or saved row differs: the
      Expense Tracker and every type are otherwise unchanged (rule 1).
