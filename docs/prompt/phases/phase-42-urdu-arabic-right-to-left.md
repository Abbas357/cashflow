# Phase 42: Urdu and Arabic script, right to left

Goal: a person can use the app in Urdu and in Arabic, written in their own letters, on screens
that read from right to left.

Proposed on 2026-12-28 and asked for by the user the same day. Decisions 74 to 77 in
`decisions.md` are ticked before it starts. No table, no migration, no package. On screen the
letters are drawn with the phone's own font (rule 14): the Android app gets no font file, so
which style Urdu is drawn in, the flowing Nastaliq or the plainer Naskh, is the phone's and is
not a decision. It reuses the frame of Phase 40 and the routine of Phase 41: the list of words
first, the sheet, the pictures, and no language offered before its review.

Part a touches the layout code of every screen, the Expense Tracker's too: a value that names
a side now names the start or the end of a line. In English, and in Roman Urdu, every picture
of `test/screenshots_test.dart` is the same to the pixel after each part. In Urdu and Arabic
it is the same screens, mirrored.

### Parts

| Part | Builds | People see |
| --- | --- | --- |
| a | Direction: every screen can be drawn right to left (42.1 to 42.3) | Nothing |
| b | Urdu (42.4, 42.5) | Urdu, once its review is in |
| c | Arabic (42.6) | Arabic, once its review is in |

Each part is one conversation; b and c end with a review as Phase 41 does. The line that
starts part b: `Implement docs/prompt/phases/phase-42-urdu-arabic-right-to-left.md, part b`

### 42.1 Where it stands

Counted by searching the code on 2026-12-28, so rough. Count again at the start of part a.

- About 290 places name a side: 70 `EdgeInsets.fromLTRB` whose left and right differ, 80
  `EdgeInsets.only` with a left or a right, 118 alignments such as `Alignment.centerLeft`, 15
  `TextAlign.left` or `right`, 2 `Positioned`. Another 413 `fromLTRB` have the same value on
  both sides and need nothing. The forms that follow the direction are used about 5 times.
- Flutter mirrors some icons by itself: `chevron_left_rounded`, `chevron_right_rounded`,
  `arrow_back_rounded`, `arrow_forward_rounded`, `undo_rounded`, the `send` icons and
  `trending_up_rounded`. It does not mirror `north_east_rounded` and `south_west_rounded`
  (`giveIcon`, `takeIcon`, `collectIcon`, `payOutIcon`) or `logout_rounded`.
- Drawn by hand, so nothing flips unless the code says so: the bus seat map (`SeatMap`), the
  committee wheel (`WheelPainter`), `SidebarIcon`, the placeholders of
  `lib/ui/widgets/lazy_rows.dart`, and the charts of `lib/ui/reports/charts.dart`.
- The start-up shell in `lib/boot.dart` fixes left to right, and `web/index.html` draws the
  loading frame itself, with the sidebar on the left and no `lang` or `dir` on the page.
- The picture run loads Roboto only (`_loadFonts`): any other letter is drawn as a box.
- On the web Flutter fetches a font for Arabic letters from Google's server when a page first
  needs one (about 0.07 MB, measured), and `web/sw.js` does not keep it.

### 42.2 Part a: what flips, and what never flips

- **Flips.** Paddings, margins and alignments that name a side take the forms that follow the
  direction (`EdgeInsetsDirectional`, `AlignmentDirectional`, `TextAlign.start`). Rows, lists
  and tables then turn by themselves: the sidebar and the menu come to the right, a back arrow
  points right, the chevron of a row points left, a label stands right of its field, and a
  column of amounts is at the left edge. The calendar of the date picker is Flutter's own.
- **Never flips.**
  - An amount, with its sign and its currency: `Rs 4,500` reads the same in every language,
    also in the middle of an Urdu sentence. `Fmt` wraps what it writes in the marks that keep
    it left to right, only when the language reads right to left: in English no text changes.
  - Phone numbers, identity numbers, the numbers of receipts, invoices and tickets, dates
    written in digits, and what is typed into an amount or a phone field.
  - The in and out colours, and the arrows that go with them (`giveIcon`, `takeIcon`).
    `trending_up_rounded` is held too: Flutter would turn it by itself.
  - The time axis of every chart: the oldest month stays at the left. The charts are drawn
    left to right and only their titles and legends follow the language.
  - The bus seat map: it is a picture of a real bus, and `BusSide` is a side of that bus.
  - The committee wheel, the keys of the calculator (`lib/ui/entry/calculator_sheet.dart`),
    the brand mark, the tailor's measurement pictures, and every paper (42.5).
- **Keys.** Where an arrow key moves something on screen (`seat_map.dart`,
  `lib/ui/tailor/measure_page.dart`, `lib/ui/guide/guide_layer.dart`) it moves the way the
  screen is drawn: the seat map as before, the others with the direction.
- **The start.** The shell in `lib/boot.dart` takes the direction from the table of languages,
  and so does the page's own loading frame: `web/index.html` reads the saved language as it
  reads the theme, puts the sidebar on the right and sets `lang` and `dir`.

### 42.3 Part a: how every screen is looked at

- A flag for building and for the picture file only, `--dart-define=DIR=rtl`, draws the app in
  English from right to left. It is in no release build and no setting.
- The whole picture set is drawn with it. The session goes through every picture with the two
  lists of 42.2, fixes what did not flip and what flipped but should not, and draws again.
  The hand-over names each picture that needed a fix and gives the folder to the user.
- The same set drawn without the flag is the same to the pixel as before the part: the
  compare script of Phase 40 says so.
- The walkthroughs (`GuideLayer`) are looked at one by one: the bubble and the ring must
  still sit on the thing they explain.

### 42.4 Part b: Urdu

- Its code is `ur`. Flutter's own widgets and the names of months and days come in Urdu with
  it; the calendar stays the one in use, and digits follow decision 76.
- **The draft starts from the reviewed Roman Urdu**, word for word, not from English: the
  list of words of Phase 41 is written in Urdu letters first and the user corrects it. Then
  the sheet and the pictures, as in Phase 41, for the reviewer of decision 77.
- **Tall letters.** Nastaliq needs about twice the height of a line of Latin letters
  (https://fonts.googleblog.com/2023/03/why-are-there-so-few-digital-nastaliq.html, to check
  when the phase starts). For this language `_loadFonts` in the picture file also loads a
  Nastaliq font: a file fetched for the run, kept outside `assets/` and never in the app.
  Every row, chip, button or tab that cuts a letter loses its fixed height.
- **The welcome popup** in Pakistan now offers English, Roman Urdu and Urdu, each written in
  itself. Nothing else about the default changes.
- **Decision 27**, reread: in Urdu the tailor's local word is the label itself, as in Roman
  Urdu. In English it stays the small word beside the label.
- **On the web** the font for Arabic letters follows decision 75. By its default the file
  Flutter would fetch from Google is hosted with the app instead, at the place Flutter is
  told to look (`fontFallbackBaseUrl`, read in Flutter 3.47: to check when the phase starts),
  fetched only when a page needs it and kept by `web/sw.js`. So Urdu works with the network
  off and no request leaves for another company. The web draws Urdu in the plain style.

### 42.5 Papers and PDF reports

Decision 74. By its default a paper, a receipt or a report that is printed or shared as
a PDF is written in English, whatever the screen's language: Phase 40 left that ready. The
same report on screen is in the language; a paper shown as a page (`PaperPage`) is the
paper itself, so it is in English too. A name someone typed in Urdu letters is treated as
today. The Share and Print buttons say "in English" beside them when the language is not.
The other choices are in `decisions.md` with their cost: the papers shown through `openPaper`
drawn in the language as pictures, which needs no font file; or a Naskh font file in the
app for the `pdf` package, about 0.3 MB, which joins Arabic letters by a fixed table and
cannot lay out Nastaliq (`arabic.dart` in the package, read in version 3.13.1).

### 42.6 Part c: Arabic

- Its code is `ar`, with no country. The date data of `intl` for a country such as `ar_EG`
  writes dates in other digits by itself, and digits are decision 76.
- Built only when decision 77 names a reader of Arabic. The draft is written from English
  in the standard written Arabic that is read from Morocco to Iraq, from a list of money
  words that the reader corrects first. Then the sheet and the pictures.
- Arabic has six plural forms. Every text with a count has all six, and the check of Phase 40
  refuses one that lacks any.
- The welcome popup offers Arabic where the phone's own language is Arabic.
- Fonts, papers and digits as decided for Urdu. If Phase 38 built the setting for the place
  of the currency sign, Arabic puts it after the amount while the person has not set one.

### 42.7 What the user does, and what a session cannot check

- Names the reviewers, reads or passes on the sheets, and looks at the pictures.
- On a real phone in Urdu: the home screen, the entry form, a cash book report, a debt with a
  reminder, and the bus seat map. Which font a phone uses for Urdu differs from phone to
  phone, and a session sees only the font of its own picture run.
- Prints one paper from a phone. Builds and uploads the Android app. The Play Store listing
  in Urdu or Arabic is the user's choice; the session drafts its text from reviewed words.

### 42.8 Tests

Few (rule 9). An amount that `Fmt` writes into a right to left sentence keeps its digits in
order, and in English the text is the same byte for byte. An install with `ur` saved starts
right to left, one with Roman Urdu left to right. The check of Phase 40 runs for `ur` and
`ar`. The entry form drawn right to left has the in and out buttons in their colours and
the amount field typed left to right.

### Acceptance criteria

- [ ] After part a, in English, every picture is the same to the pixel as before, and with
      `DIR=rtl` no picture has a thing from the "never flips" list turned around.
- [ ] In Urdu the cash book opens with the menu on the right, `Rs 4,500` reading as in
      English, Cash In green and Cash Out red, and no letter cut in any row.
- [ ] A chart of six months has the oldest month at the left in Urdu as in English.
- [ ] Urdu and Arabic are offered only after their reviews; before that the app offers what
      it offered before.
- [ ] A PDF report made while the screen is in Urdu follows decision 74 and opens with
      every word readable.
- [ ] On the web, after one visit with Urdu chosen, the app opens in Urdu with the network
      off, with letters and not boxes.
- [ ] The Android download grew by the texts only and holds no new font file, unless decision 74
      says so; the hand-over gives it before and after with `tool/android_size.sh`.
- [ ] Nothing else changes: English and Roman Urdu look and work as before, no saved row is
      rewritten, and an install stays in its language until its owner chooses (rule 1).
