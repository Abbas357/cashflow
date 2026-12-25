# Phase 28: How-to videos

Goal: one short, calm video for each account type that shows its normal screens and explains, in
a few words each, every step, every feature and every report, ready to upload to YouTube.

"Module" in the user's request means account type (their answer, 2026-12-25), so there are 19
videos, one for each type that is Done. The user also said that day: not the screens of the guided
start, but the normal screens, with the reports and every feature. Decision 31 in `decisions.md`
applies. No table, no migration and no package in `pubspec.yaml`. This phase makes files; nothing
in the app changes. Reuses the accounts full of examples in `test/screenshots_test.dart` (`_seed`).

While they were made the user asked for one more (2026-12-25): a general video on the main screen
of Cash Flow, its account types and its reports. So there are 20.

Showing the videos inside the app is the phase after this one. It is written once they are on
YouTube and have their addresses.

### 28.1 What a video is

- One account type, in about two minutes and always under three.
- It opens with a card: the type's icon, its name and one sentence on what it is for.
- Then it starts where the viewer starts: a new account is made and named, its screen is empty, and
  the first thing is added to it with the button used every day.
- Then "Use it for some weeks, and it looks like this": the same account, full, with its other
  features, the menu, and each report.
- It ends with a card: "That is all. Now it is your turn."
- No presenter and no face: the app's own screens fill the picture.

### 28.2 What a scene shows

- The real screen of the app, drawn from the app's own code, light theme, on a phone: first the
  viewer's own new and empty account, later one that is in use, with people, amounts, some paid
  and some late. Not the guided start: no box, no arrow and no dark screen.
- Above it, in large letters, the words being spoken: one or two short sentences, at most 16
  words. It can be followed with the sound off.
- A red frame, a little bold, goes round the thing that is spoken of, when it is one thing
  (decision 31). It closes in on it and then stays still.
- What is typed appears letter by letter. A button that is pressed shows the tap, and the next
  screen follows softly.
- One thing at a time, and each scene rests a moment after the voice stops.

### 28.3 What is in each video

The features are those of the type's Help topic (`lib/ui/help/how_to_use_page.dart`) and the
reports those of its menu (`lib/ui/navigation/menu_items.dart`). If this table and the app differ,
the app is right. Where all of it does not fit, features are shown together in one scene. Since the
videos start from an empty account and may not grow (28.8), a few small ones are on the screen but
no longer spoken of: skipping a bill, the instant sale and counting the stock, putting off a to-do,
cancelling a booking and its slip. The dark theme is no longer in the general video.

| Type | Features | Reports |
| --- | --- | --- |
| Cash Flow, the whole app | The main screen, changing the account, every account type, a new account, Help, the dark theme, sharing, settings, backup, signing in | The four of a cash book, and that each type has its own |
| Expense Tracker | Cash In, Cash Out, note, photo, date, an entry with its history, days to years, search, sorting, Transfer money | Insights, Account summary, Transactions, PDF and CSV |
| Debt Tracker | Give, Take, Settle, due date, a person's page, reminder | Balances, Due dates |
| Savings Goal | New goal, Add, Withdraw, on track or behind, finished | Progress, Saved by month |
| Committee | Set up, members and shares, the wheel, Collect, Pay out, the rounds, reminder | Rounds, Payments |
| Bills and Subscriptions | Add bill, repeats, Mark paid, skip, also as Cash Out, cost a year, month view, pause and end | This month, Cost per year |
| Group Expenses | The people, Add expense, ways to split, who owes whom, Settle up, summary | Balances, Spending |
| Shop | Products, scan, sell, Charge, credit, instant and quick sale, restock and count, sales and returns, customers, the till | Sales, Stock, Customer dues |
| Rent and Tenants | Add tenant, Collect rent, receipt, months in colour, change the rent, tenant leaving, costs, reminder | Collection, Arrears, Units |
| Fee Collection | Groups, Add member, a list at once, Collect fee, receipt, charges, change the fee, moving and leaving, remind all | Collection, Unpaid, By group |
| Staff and Salary | Add employee, advance, bonus, deduction, days absent, Pay salary, pay everyone, salary slip, raise, leaving | Payroll, Advances |
| Project | Set up, budget, Add cost, Receive payment, change the price, statement, finished | Budget, Profit |
| Invoices | Business details, New invoice, estimate and issue, Receive payment, PDF and send, customer's page, reminder | Sales, Outstanding, By customer, Tax |
| Grocery and Ration | The list, start the month, budget, Buy, Add item, price of a thing over time, send the list | This month, Price changes, By month |
| Bookings and Rentals | Things for hire, New booking, what is free, Receive payment, hand over, return and deposit, cancel, calendar, slip | Bookings, Use, Dues, Deposits |
| Clinic | Set up, New visit, tokens, Receive payment, doctors and shares, costs, close the day, reminder | Daily summary, By doctor, By service, Patient dues |
| Bus Fare | Buses and routes, trips, the seats, Issue ticket, Reserve, ticket and scan, change or cancel, costs and close, passenger list | Day, Destinations, By month, Routes and buses, Coming days, Dues |
| Tailor | Set up, Take measurements, New order, Cutting to Ready, Deliver, Receive payment, receipt and work slip, reminder | Orders, Work, Garments, Dues |
| Financial To-do | Add, kinds, steps, repeat, Finish, part of it, Later, can I afford it, reminder | Coming up, Planned and real |
| Instalment Plans | New plan, the due days, Receive payment, receipt, agreement and statement, finish early, move the days, remind late | Collection, Late, Coming months, Plans |

### 28.4 The voice

- Sweet, warm, female and calm, about 195 words a minute with pauses between the scenes, the same
  in all the videos (decision 31).
- It says the words on the screen, no more. No music.
- The speech is written back to text by a program and compared with the script, so a word said
  wrongly is found. It is then spelled for the voice until it is right; the words on the screen
  stay.
- The sound is brought to the same loudness in all of them.

### 28.5 The examples in them

- Money in Rs. Names and places are made up, and so is the name of whoever uses the app. Every
  phone number is 0300 0000000 and every identity card number is zeros. No real person, email
  address or account is in any video.
- What is typed fits the type: a goal is "New phone", a bill "Electricity", a product "Sugar, 1
  kg", each with an amount that a person would believe.
- Nothing is read from the live project.

### 28.6 How they are made

- Everything is made by scripts in `tool/videos/`, with one command for one video and one for all,
  so a video can be made again when its screens change. `README.md` says how.
- The voice (Supertonic 3, voice `F4`, OpenRAIL-M) and the drawing tools are installed for the work
  and are not part of the app: the web app and the APK do not grow by a byte. The voice comes from
  huggingface.co and us.aws.cdn.hf.co, which the user allowed in the cloud environment.
- The finished videos are not committed, because a repository keeps every version of a file for
  ever. They are given to the user in the conversation.
- A sample, Rent and Tenants (27 scenes, 2:47), was made on 2026-12-25 to try all this. What it
  taught:
  - A button whose text style names no font is drawn as blocks, so the styles are given `Roboto`
    in the copy of the app that is drawn.
  - The first 20 videos had another voice (Kokoro's `af_heart`) at 137 words a minute, which the
    user found too slow (2026-12-25).

### 28.7 What is handed over

- For each one: the video (`<code>.mp4`, 1080 x 1920; the general one is `cashflow.mp4`) and its subtitles (`<code>.srt`).
- `docs/videos.md`: for each video a title, a description and tags to paste into YouTube.
- Its address goes into the Supabase table `how_to_videos` (migration 0028), which the next phase
  reads.
- The user uploads them: the agent has no access to the YouTube channel. Embedding has to stay
  allowed on each one, and "Made for kids" is No.

### 28.8 Made again from an empty account

Asked for by the user on 2026-12-25: a video that opens on a full account confuses somebody whose
own is new, so each starts with making the account, its empty screen and the first entry. No video
may be longer than it was, so lines that said the same twice went.

### Acceptance criteria

- [x] 20 videos, one for each account type and one for the whole app, each under three minutes.
- [x] Every feature of 28.3 but the few named there, and every report, is in its type's video, on a
      normal screen.
- [x] Each starts with a new, empty account and its first entry, and none is longer than the one it
      replaces.
- [x] The same voice, pace and loudness in all of them, and the speech, written back to text, says
      what the script says.
- [x] A picture of every scene of every video was looked at: the words fit, the frame is on the
      right thing, no label is missing or cut.
- [x] The words above the screen can be read on a phone 360 px wide without making the video full
      screen.
- [x] No real person's data in any of them.
- [x] Each has its subtitles, title, description and tags.
- [x] Nothing in `lib/` has changed, and `flutter analyze` and `flutter test` pass.
