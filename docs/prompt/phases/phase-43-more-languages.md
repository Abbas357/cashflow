# Phase 43: Hindi, Bengali and the next languages

Goal: one more language is added in one conversation by a fixed routine, with a named person
who reads it, starting with Hindi and Bengali.

Proposed on 2026-12-28 and asked for by the user the same day. This file is not one piece of
work but a routine that is run once for each language. Decisions 78 to 80 in `decisions.md` are
ticked before the first run. No table, no migration, no package, and no font file in the Android
app (rule 14). It reuses the frame of Phase 40, the review of Phase 41 and, for a language in
Arabic letters, the direction of Phase 42 part a.

For the languages that exist, the Expense Tracker and every other screen change in one place:
the list under Language in Settings has one more line. In the new language it is the same
screens in other words.

### Parts

One conversation for each language, and a short second one when its review is in. The lines
that start them, for Hindi:
`Implement docs/prompt/phases/phase-43-more-languages.md, Hindi`
`Implement docs/prompt/phases/phase-43-more-languages.md, Hindi, the review`

### 43.1 The order, and what each language finds ready

Decision 78 gives the order and, for each language, the reviewer. By its default a language
is built only when its reviewer is named (decision 79). India had 18 of the installs and
Bangladesh 3 on 2026-12-28, so Hindi and Bengali come first; then the four
languages a machine drafts best; then by installs.

What Flutter's own widgets and the month names of `intl` already have was read in Flutter
3.47 and `intl` 0.20.3 on 2026-12-28: to check when a language's conversation starts.

| Language | Code | Letters | Flutter's widgets | Month names | It needs |
| --- | --- | --- | --- | --- | --- |
| Hindi | `hi` | Devanagari | Yes | Yes | A font on the web (43.4) |
| Bengali | `bn` | Bengali | Yes | Yes, in Bengali digits unless told | A font on the web; the digits of 43.3 |
| Indonesian | `id` | Latin | Yes | Yes | Nothing |
| French, Spanish, Portuguese | `fr`, `es`, `pt` | Latin | Yes | Yes | Nothing |
| Pashto | `ps` | Arabic, right to left | Yes | Yes, in its own digits unless told | Phase 42 part a |
| Persian | `fa` | Arabic, right to left | Yes | Yes, in its own digits unless told | Phase 42 part a |
| Sindhi | `sd` | Arabic, right to left | No | No | Phase 42 part a; widgets and months borrowed from Urdu |
| Punjabi | `pa` | See below | Only in Gurmukhi | Only in Gurmukhi | The reviewer says which letters |
| Filipino | `fil` | Latin | Yes | Yes | Nothing |

Punjabi is written in Gurmukhi letters in India and in Arabic letters in Pakistan. Flutter
and `intl` have the first only. Most installs are in Pakistan, so the question goes to the
reviewer before anything is drafted.

### 43.2 The routine

1. **Before.** The user names the reviewer and says yes to the language. Without both the
   conversation does not start.
2. **The row.** One row in the table of languages of Phase 40: the code, the language's name
   written in itself, its direction, the language of Flutter's widgets, the language of the
   month names, and "not ready". If Phase 38 built the setting for the place of the currency
   sign, the row also gives the language's usual place (after the amount in French and
   Spanish), used only while the person has not set one.
3. **The words first.** The list of money words of Phase 41, the same English terms, is
   drafted in the language and corrected by the reviewer before any sentence is written.
4. **The draft.** Every group of texts, from English, with the translators' notes and every
   plural form the language has. The order of work and of review: what all types share and
   the cash book, then the types most used (the count `types` of Phase 34 if it is there),
   then the rest, Help last.
5. **What the reviewer gets**, as files at the end of the conversation: the list of words,
   the sheet written by the script of Phase 41, and the whole picture set in the language
   (`LANG`), each picture with the file name of its English one.
6. **The review comes in.** The second conversation reads the corrected sheet back, draws
   the pictures again and marks the language ready. A group nobody reviewed stays in English
   and the hand-over names it.
7. **The measure** of 43.5, and the list of what stays in English (43.3), in the hand-over.

A shared sheet that any volunteer can write in is not built: wordings come in through a
named reviewer, and through "Suggest a better word" of Phase 41, which every language has.

### 43.3 What is translated, and what is left in English

- Translated: every screen, Help, the guides, refusals and messages, reminders on the phone,
  the message of `showSendReminder`, and reports on screen.
- **Papers and PDF reports.** In a language of Latin letters they are in the language, and
  the check makes sure every one of its texts passes `Pdf.writes`: Helvetica has the letters
  with codes up to 255, which covers Indonesian, Spanish, Portuguese, Filipino and French
  but for the joined oe, which is written as two letters, and curled quotes, which are
  written straight. In a language of other letters they follow what the user decided for
  Urdu in Phase 42: by its default, English.
- **Digits.** As decided in Phase 42: by its default 0 to 9 in every language. Bengali digits
  as a choice for Bangladesh are not built. The trap: `intl` writes dates for `bn`, `fa`, `ps`
  and some others in the language's own digits unless told not to
  (`DateFormat.useNativeDigitsByDefaultFor`), so a date and an amount in one row would
  disagree. `Fmt` tells it.
- Left in English in every language, and said in each hand-over: the privacy policy (unless
  the user chose otherwise in Phase 40), the how-to videos (decision 31), the two pushes the
  server writes, the names of currencies, every note and name already saved, and for Sindhi
  and Punjabi in Arabic letters the texts of Flutter's own widgets.
- **Where it is offered.** In Settings, by its own name. The welcome popup offers it, beside
  English, where the phone's own language is that language. No list of countries is kept.
  An install that exists is never switched.

### 43.4 How it is looked at

- The session goes through the whole picture set in the language: no text cut, none running
  over its button, no English left where a translation exists. French, Spanish and
  Portuguese words are longer than English ones, and Devanagari and Bengali letters carry
  marks above and below the line: both find the rows that Phase 42 did not.
- For letters other than Latin the picture run needs a font, as in Phase 42: a file fetched
  for the run, loaded by `_loadFonts`, kept outside `assets/` and never in the app.
- A language read from right to left is checked against the two lists of Phase 42 (what
  flips, what never flips).
- **On the web** a script the browser's app has no font for is fetched by Flutter from
  Google's server on first need. Decision 80: by its default the file is hosted with the
  web app, as for Arabic letters in Phase 42, fetched only when a page needs it and kept by
  `web/sw.js`. Measured on 2026-12-28: Devanagari 0.06 MB, Bengali 0.06 MB.
- On a phone the letters are the phone's own (rule 14). The reviewer or the user looks at
  the home screen, the entry form and one report on a real phone before the language is
  marked ready: a session cannot see a phone's font.

### 43.5 What is measured

- The Android download before and after, with `tool/android_size.sh`. It may grow by the
  texts and by nothing else: compare with what Phase 40 measured for 1,000 texts. More than
  that, or any font file in the Android app, and the session stops and asks.
- `main.dart.js` before and after: it grows by the row of 43.2 only. The size of the
  language's part on the web is given beside it.
- With the language chosen and the network off, a release web build opens a cash book in it
  after one visit.

### 43.6 What the user does, and what a session cannot check

- Names the reviewer, passes the sheet and the pictures on, and brings the answer back.
- Looks on a real phone, or asks the reviewer to. Builds and uploads the Android app.
- Decides whether the Play Store listing gets the language. The session drafts the text
  from reviewed words; whether it reads well to a customer is the reviewer's to say.

### 43.7 Tests

Few (rule 9). The check of Phase 40 runs for every language, so a new one adds no test of
its own but for what is special to it: for Bengali, that a date `Fmt` writes has the digits
0 to 9; for a language of Latin letters, that every text passes `Pdf.writes`.

### Acceptance criteria

- [ ] Decisions 78 to 80 are ticked, and the language's conversation started with a
      named reviewer.
- [ ] The first conversation ends with the list of words, the sheet and the pictures, and
      the app offers what it offered before; the language appears only after its review.
- [ ] Choosing Hindi in Settings turns the cash book, its entry form and its report into
      Hindi at once, with the network off.
- [ ] On the web in Hindi the letters are letters and not boxes, also with the network off
      after one visit.
- [ ] In Bengali a line of the cash book shows its date and its amount in the same digits.
- [ ] The Android download grew by the texts only, holds no new font file, and the hand-over
      gives the figures and the list of what stays in English.
- [ ] Nothing else changes: every language that existed has the same pictures as before but
      for the list in Settings, no saved row is rewritten, and an install stays in its
      language until its owner chooses (rule 1).
