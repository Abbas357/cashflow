# Phase 28: How-to videos

Goal: one short, calm video for each account type that shows how to use it, step by step, ready
to upload to YouTube.

"Module" in the user's request means account type (their answer, 2026-12-25), so there are 19
videos, one for each type that is Done. Decision 31 in `decisions.md` applies. No table, no
migration and no package in `pubspec.yaml`. This phase makes files; the app itself changes in one
small place only (28.5).
Reuses the steps of the guided start (Phase 27, `typeGuide`) and the way `test/screenshots_test.dart`
draws screens; see `CHANGELOG.md`.

Showing the videos inside the app is the phase after this one. It is written once they are on
YouTube and have their addresses.

### 28.1 What a video is

- One account type, about one minute and never more than two.
- It opens with a card: the type's icon, its name and one sentence on what it is for.
- Then the steps of that type's walkthrough, in the same order and the same words, so that the
  video and the app never say two different things. Each step is one scene.
- It ends with a card: "That is all. Now it is your turn."
- No presenter and no face: the app's own screens fill the picture.

### 28.2 What a scene shows

- The real screen of the app, drawn from the app's own code, light theme, on a phone. Never a
  drawing of it.
- Above it, in large letters, the words being spoken. It can be followed with the sound off.
- The button or field the step is about stays bright with a white frame, and the rest goes darker,
  as in the walkthrough.
- What is typed appears letter by letter. A button that is pressed shows the tap, and the next
  screen follows softly.
- "2 of 7" in the corner says how far one is.
- One thing at a time: nothing moves while something else is being explained, and each scene rests
  about a second after the voice stops.

### 28.3 The voice

- Soft, female and unhurried, the same in all 19 videos (decision 31).
- It says the words on the screen, no more. The opening sentence of each type is below.
- Every video is listened to by the numbers: the speech is written back to text by a program and
  compared with the script, so a word said wrongly (Rs, PDF, a name) is found. A sentence that
  comes out wrong is spelled for the voice until it is right; the words on the screen stay.
- The sound is brought to the same loudness in all of them. No music.

| Type | The opening sentence |
| --- | --- |
| Expense Tracker | This is the Expense Tracker. It is a simple cash book, for money that comes in and money that goes out. |
| Debt Tracker | This is the Debt Tracker. It remembers who owes you money, and whom you owe. |
| Savings Goal | This is Savings Goal. It helps you put money aside for something you want, and shows how far you have come. |
| Committee | This is Committee. Everyone pays a share each round, and one member takes the pot. |
| Bills and Subscriptions | This is Bills and Subscriptions. It knows when each bill is due, and reminds you before the day. |
| Group Expenses | This is Group Expenses. It shares the cost of a trip, a flat or a dinner, and shows who owes whom. |
| Shop | This is Shop. It sells your products, takes the money, and counts the stock for you. |
| Rent and Tenants | This is Rent and Tenants. It keeps the rent of every house, flat or shop, month by month. |
| Fee Collection | This is Fee Collection. It is for an academy, a tuition centre or a gym with monthly fees. |
| Staff and Salary | This is Staff and Salary. It works out what each person is paid, with advances and days absent. |
| Project | This is Project. It follows one job: what it costs you, and what the client has paid. |
| Invoices | This is Invoices. It makes bills for your customers, and shows who has not paid yet. |
| Grocery and Ration | This is Grocery and Ration. It keeps the list for the month, and what is left of the budget. |
| Bookings and Rentals | This is Bookings and Rentals. It is for anything you hire out by the day, such as a hall, a car or chairs. |
| Clinic | This is Clinic. It gives each patient a token, and counts the fees of the day. |
| Bus Fare | This is Bus Fare. It sells the seats of each trip, with a ticket for every passenger. |
| Tailor | This is Tailor. It keeps measurements, orders and the day each one must be ready. |
| Financial To-do | This is Financial To-do. It is a list of things to buy, to collect and to pay. |
| Instalment Plans | This is Instalment Plans. It shows who pays by instalments, what is due, and who is late. |

### 28.4 The examples in them

- Money in Rs. Names and places are made up. No real person, phone number, email address or
  account is in any video, and the name of whoever uses the app is a made-up one too.
- What is typed fits the type. The pictures of the guided start type "Ali Raza" into every field
  called name; in a video a goal is "New phone", a bill "Electricity", a product "Sugar, 1 kg"
  and a thing for hire "Wedding hall", each with an amount that a person would believe.
- What a step points at is as someone would find it: in Shop there is a product in stock and on
  the ticket when the voice speaks of Charge, so the button is not grey.
- Nothing is read from the live project: each video starts from a new, empty account.

### 28.5 How they are made

- Everything is made by scripts in `tool/videos/`, with one command for one type and one for all,
  so a video can be made again when its screens change. `README.md` says how.
- The voice and the drawing tools are installed for the work and are not part of the app: the web
  app and the APK do not grow by a byte.
- The finished videos are not committed, because a repository keeps every version of a file for
  ever. They are given to the user in the conversation.
- Tried on 2026-12-25, before this was written: every step of all 19 types can be drawn this way.
  Three traps were met. A button whose text style names no font is drawn as blocks, so the styles
  need `Roboto` while drawing. A text field has a scroller of its own, so the page's scroller is
  the tallest one that goes down. And the dialog that starts a month in Grocery
  (`openStartMonth`, `lib/ui/grocery/grocery_forms.dart`) lets go of its text field while it is
  still closing, which stops a debug build. Putting that right, there and in the two dialogs like
  it in the same file, is the one change this phase makes in `lib/`.

### 28.6 What is handed over

- For each type: the video (`<code>.mp4`, 1080p) and its subtitles (`<code>.srt`) for YouTube.
- `docs/videos.md`: for each video a title, a description and tags to paste into YouTube, and an
  empty place for its address. The next phase reads the addresses from there.
- The user uploads them: the agent has no access to the YouTube channel. YouTube has to allow
  embedding on each one (it does unless it is turned off), and "Made for kids" is No.

### Acceptance criteria

- [ ] 19 videos, one for each account type, each under two minutes.
- [ ] Every step of every type's walkthrough is in its video, in order.
- [ ] The same voice, pace and loudness in all of them, and the speech, written back to text, says
      what the script says.
- [ ] A picture of every scene of every video was looked at: the words fit, the frame is on the
      right button, no label is missing or cut.
- [ ] All words can be read on a phone 360 px wide without making the video full screen.
- [ ] No real person's data in any of them.
- [ ] Each has its subtitles, title, description and tags.
- [ ] `flutter analyze` and `flutter test` pass, and nothing in `lib/` has changed but the dialogs
      of 28.5.
