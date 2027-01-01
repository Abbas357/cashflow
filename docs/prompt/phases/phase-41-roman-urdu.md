# Phase 41: Roman Urdu

Goal: a person in Pakistan can use the app in Urdu written in Latin letters, the way most
people there type, and choose it in Settings or in the welcome popup with no connection.

Held: on 2027-01-01 the user chose to keep the app in English only for now, so this phase and the
languages after it (42 and 43) are built only when the user names their file.

Proposed on 2026-12-28 and asked for by the user the same day. It is the first language and the
cheapest: no font, no right to left, and the papers and PDF reports can write it as they are. It
also proves the routine that Phases 42 and 43 repeat. Decisions 69 to 73 in `decisions.md` are
ticked before it starts. No table and no package; no migration unless decision 73 asks for one.
It uses the frame of Phase 40 as it is: the groups of texts, the table of languages, the check,
and the `LANG` flag of `test/screenshots_test.dart`.

In English the Expense Tracker does not change. Two things around it do: Settings now shows
the row Language under Appearance, because there are two languages, and the welcome popup of
a new install in Pakistan has one more line. In Roman Urdu it is the same screens with other
words. No layout, order, colour or behaviour changes in either.

### Parts

One conversation writes the language and hands over what is to be reviewed (41.3). People are
not offered the language until the review is in. Bringing the review in is a short second
conversation, started with: `Implement docs/prompt/phases/phase-41-roman-urdu.md, the review`

### 41.1 The words first

A machine translates Urdu in its own letters better than Roman Urdu, so a person who reads it
every day must agree the words (https://arxiv.org/abs/2510.17460, to check when the phase
starts). Before any sentence is written, the user corrects this list (decision 70). Every
text is then written from it, and the same English word always becomes the same word.

| English | Proposed | Other choice |
| --- | --- | --- |
| Cash In, Cash Out | Cash In, Cash Out (kept: the two buttons people know) | Aamdani, Kharcha |
| Balance | Balance | Baqi raqam |
| Account, cash book | Khata | Account |
| Entry | Entry | Indraj |
| Amount, Note | Raqam, Tafseel | Amount, Note |
| Debt | Udhaar | Qarz |
| I gave, I took | Maine diye, Maine liye | Diye, Liye |
| Left (still to pay) | Baqaya | Baqi |
| Paid, Received | Ada kiya, Wasool hua | Paid, Received |
| Late, Reminder | Late, Reminder | Dair se, Yaad dehani |
| Receipt, Report | Raseed, Report | Receipt |
| Rent, Salary, Instalment | Kiraya, Tankhwah, Qist | |
| Savings, Committee | Bachat, Committee | |
| Customer, Supplier | Gahak, Supplier | Customer |
| Today, Yesterday | Aaj, Kal | |
| Tomorrow | Kal inside a sentence, Aane wala kal where it stands alone | |
| Save, Delete, Cancel | Save karein, Delete karein, Cancel | Mehfooz karein, Mita dein |

The list also fixes how words are spelt and how people are spoken to, because Roman Urdu has
no fixed spelling: one spelling for each word everywhere (`udhaar`, never `udhar`; `karein`,
never `karen`), the polite `aap`, short sentences, and an English word kept wherever people
in Pakistan say it every day (Cash, Balance, Report, Bill, Total). Only the letters a to z:
no marks over or under a letter. The list is kept in the repository beside the translation
files, for the next person who writes a text.

### 41.2 The language in the frame of Phase 40

- **Its code is not `ur`.** Flutter decides right to left by the language code alone, and `ur`
  is on its list; its own widgets would then also speak Urdu in Arabic letters. Phase 42 needs
  `ur` for exactly that. The generator refuses a file whose code has a script part unless the
  file of the plain language is there too. (Both read in Flutter 3.47 on 2026-12-28: to check
  when the phase starts.) So Roman Urdu gets its own code in the table of languages, and its
  row says: left to right; Flutter's own widgets in English; names of months and days in
  English, as people write them (5 Dec 2026).
- Its name in the list of languages is "Roman Urdu", written so in every language.
- Numbers, grouping and the currency are the person's settings and do not change with the
  language. Digits stay 0 to 9.
- A text Roman Urdu does not have is shown in English, if the user chose so in Phase 40.
- **Hinglish**, Hindi in Latin letters, is decision 71. By its default it is not made. With
  "yes" it is a conversation of its own by this same file, with its own list of words and a
  reviewer who reads Hindi. Nothing of it is built here.

### 41.3 The draft and the review

The session writes the first draft of every group from the list of 41.1 and the translators'
notes. A draft alone is never offered to people. The reviewer of decision 69 gets three
things, and the conversation ends by handing them over as files:

- **The list of 41.1** as it now stands, with every word the draft needed that was not on it.
- **A sheet**: one CSV file that opens in Excel and Google Sheets, one row for each text, with
  the group, the text's name, the English, the Roman Urdu, the translator's note, the name of
  a picture that shows it, and an empty column for a better wording. The cash book and what
  all types share come first, then each type. A new script in `tool/` writes the sheet from
  the translation files and reads a corrected one back. It refuses a row whose values (a
  name, an amount, a count) are not the ones the English has.
- **Pictures**: the whole set of `test/screenshots_test.dart` drawn in Roman Urdu, each with
  the same file name as its English picture, so the two can be laid side by side.

Until the review is in, the language's row in the table of Phase 40 says "not ready": the
code is in the app, and nobody sees the choice. The second conversation reads the corrected
sheet back, draws the pictures again, marks the language ready, and names in its hand-over
every group that was not reviewed. By the default of decision 69 such a group stays in English.

### 41.4 Where it is chosen

- **Settings.** The row Language under Appearance (Phase 40) now shows: English, Roman Urdu.
  Choosing one changes every screen at once, with no restart and no connection.
- **The welcome popup** (`lib/ui/welcome/welcome_dialog.dart`). Where the country the app
  already knows is Pakistan (`SettingsController.country`, set at start from the phone's
  region), the popup has one more line above the currency: the two languages, to tap. It is
  the only place the country is used for this. Nothing is asked of the network.
- **The default** follows decision 72: by its default a new install in Pakistan starts in
  English and is offered Roman Urdu in the popup. An install that exists is never switched
  and is not interrupted: it finds the row in Settings.
- On the web the texts of Roman Urdu are a part (Phase 40). Choosing it once with a
  connection keeps it; after that it opens with the network off like the rest of the app.
- The choice is on the device only. It is in no table and no backup file, and signing in on
  a second phone does not bring it along.
- **Counting who chose it** is decision 73. The counts of Phase 34 hold the phone's
  language, not the app's. By the default nothing new is sent and the privacy texts are not
  touched. With "yes" the app's language is one more count, which the server of Phase 34
  takes already (`app_language`); only if it does not, a migration (rule 2). Then a line in
  `lib/core/legal/privacy_policy.dart` and `web/privacy/index.html`, and the same in the
  Play Store form, which is the user's.

### 41.5 What follows the language, and what stays in English

- Follows: every screen, Help, the guides, refusals and messages, reminders on the phone
  (`Reminders` replaces the waiting ones, Phase 40), the message of `showSendReminder`,
  receipts, papers and reports on screen and as PDF. Helvetica has every letter Roman Urdu
  uses, so `Pdf.writes` stays true and no paper becomes a picture because of the language.
- **The tailor's words.** Decision 27 shows the local word small beside the English where the
  country is Pakistan (`localWord` in `lib/data/models/tailor_start.dart`). In Roman Urdu the
  local word is the label itself and the small word is not shown twice. In English nothing
  changes. The starter garments of a new Tailor account are written in the chosen language.
- Stays in English, and the hand-over says so: the privacy policy (unless the user chose
  otherwise in Phase 40), the how-to videos (decision 31), the two pushes the server writes,
  Flutter's own widgets such as the date picker, the names of currencies, and every note or
  name already saved.
- **Suggest a better word.** One row at the end of the Language choice. It opens the person's
  own email app with a letter to the first address of `privacyEmails`, with the language in
  the subject, or the Send feedback button of Phase 34 if that was built. Nothing is sent by
  the app itself.

### 41.6 What the user does, and what a session cannot check

- Before: corrects the list of 41.1 and names the reviewer.
- After the first conversation: the reviewer reads the sheet and looks at the pictures. A
  session cannot judge whether a sentence sounds right to a shopkeeper in Lahore.
- After the review: the user builds and uploads the Android app, tries the popup on a phone
  set to Pakistan, and decides whether the Play Store listing gets a text and pictures in
  Roman Urdu. The session drafts that text from the reviewed words; the pictures come from
  the picture set. Uploading them is the user's.

### 41.7 Tests

Few (rule 9). The check of Phase 40 now also runs for Roman Urdu, with one line more: every
Roman Urdu text passes `Pdf.writes`. An install with Roman Urdu saved starts left to right,
with a date picker in English. The sheet script writes a sheet and reads it back unchanged,
and refuses a row with a missing value. No test for a screen: the pictures are the check.

### Acceptance criteria

- [ ] Decisions 69 to 73 are ticked, and the list of 41.1 as corrected by the user is in
      the repository.
- [ ] After the first conversation the app still offers English only, and the hand-over gives
      the sheet, the pictures in Roman Urdu and the count of texts in each group.
- [ ] After the review, choosing Roman Urdu in Settings turns the cash book, its entry form
      and its report into Roman Urdu at once, left to right, with the network off.
- [ ] On a phone whose region is Pakistan a new install is offered the two languages in the
      welcome popup; on a phone in another country the popup is as before.
- [ ] A debt reminder for 4,500 from Ali waiting on the phone is in Roman Urdu after the
      change, and a PDF report of the cash book opens with every word readable.
- [ ] The Android download grew by no more than the texts: the hand-over gives it before and
      after with `tool/android_size.sh`, and `main.dart.js` grew by nothing but the row of the
      language.
- [ ] Nothing else changes: in English every picture of `test/screenshots_test.dart` is the
      same as before but for Settings and the welcome popup in Pakistan, no saved row is
      rewritten, and an install that exists stays in English until its owner chooses (rule 1).
