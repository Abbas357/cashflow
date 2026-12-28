# Phase 50: A home screen widget

Goal: Cash In and Cash Out are one tap away from the phone's home screen, without opening the
app first.

Held. It is built only when the counts show that the icon shortcuts from Phase 37 are used:
the count "an entry form was opened from an icon shortcut", which Phase 37 adds to the
anonymous counts of Phase 34. Without those counts the user decides from what people ask.

Proposed on 2026-12-28 and asked for by the user the same day. Decisions 95 (the package and
native code) and 96 (amounts on the home screen) apply: see "Decisions" in `decisions.md`. No
table, no migration and no new local database version. It reuses the way into the entry form
that the icon shortcuts of Phase 37 made, the lock and "Hide amounts" of Phase 36 and the
translation files of Phase 40. Android only: the web app has no widget. It does not change the
Expense Tracker: the buttons open the entry form as it is (`Routes.newEntry`).

### 50.1 What it would build

- **A small widget** with the name of the book and two buttons, Cash In and Cash Out, in the
  bright colours of the app's own buttons, light and dark with the phone, no gradient.
- **The book** is chosen by the rule of Phase 37's icon shortcuts, which is used and not
  written a second time. A button opens the app on that book's entry form. With the lock of
  Phase 36 on, the lock comes first: the widget is no way round it.
- **Amounts, only when the person asks.** A fresh widget shows no amount. A switch in
  Settings, off at first, "Show today's totals on the widget", adds today's in and today's
  out. A balance is never shown unless decision 96 says the person may switch that on too.
- **The lock and "Hide amounts" win.** While either is on, the widget shows the buttons only,
  whatever the switch says, and the numbers kept for it are wiped at once.
- **Where the numbers come from.** A widget cannot open the app's database while the app is
  closed. So the app hands it today's two totals and their date whenever the book changes and
  at each start. The widget shows them only on that date: after midnight, the buttons alone.
  An entry made on another phone reaches it when the app is next opened, and Help says so.
- **Text only.** The layout has words and shapes, no picture. From Android 17 a widget whose
  pictures take too much memory is refused for apps that target it
  (https://developer.android.com/about/versions/17/behavior-changes-17, read on 2026-12-28).
- **Native code.** The package `home_widget` (0.11.0 on pub.dev on 2026-12-28) carries data to
  a widget, but its page says the widget itself is still written in native code. So the phase
  adds Kotlin beside `MainActivity.kt`, a layout file and a receiver in `AndroidManifest.xml`,
  all to be kept working with each new Android level. The package's size is not known: it is
  measured first with `tool/android_size.sh` and asked again if it is over 0.5 MB (rule 14).
- **Privacy.** Nothing leaves the phone. `lib/core/legal/privacy_policy.dart` and
  `web/privacy/index.html` gain one sentence: the widget shows amounts on the home screen only
  after the person has switched them on. The Play Store form does not change. Trap:
  Android's own backup can copy an app's small settings into the person's Google account.
  Phase 35 limits it to the database, and the widget's numbers are kept out of it too.

### 50.2 What the user does, and what a session cannot check

A session has no home screen. On two phones, one of them a cheap one with the maker's own
launcher: place the widget; tap each button with the app closed, open, and locked; switch the
totals on and off; switch "Hide amounts" on and see the numbers go at once; restart the phone;
look again after midnight; look in light and dark and with large text.

### 50.3 What it must never do

- Show a balance, or any amount, on the home screen before the person has switched it on.
- Show an amount while the lock or "Hide amounts" is on, or keep one in the widget's store
  after either was switched on.
- Open a book past the lock, save an entry without the form, or show yesterday's totals as today's.

### 50.4 Tests

One small file (rule 9), for what could show money to the wrong eyes: from the switch, the
lock, "Hide amounts", the kept date and today's date, what the widget may show. The widget
itself cannot be tested in a session.

### Acceptance criteria

- [ ] Decisions 95 and 96 are ticked, and the Android download was measured before and after.
- [ ] A fresh widget shows the book's name and the two buttons, and no amount.
- [ ] Each button opens the entry form of the right book, and the lock first when it is on.
- [ ] With the switch on, today's in and out are right after an entry is added, changed or
      deleted, and are gone after midnight.
- [ ] Switching on the lock or "Hide amounts" removes the amounts from the widget at once.
- [ ] The user has walked 50.2 on two phones, and the hand-over says what was found.
- [ ] The privacy text and its web page say the same, and the web app has no trace of it.
- [ ] The Expense Tracker and every type are unchanged: the entry form, its saved rows and
      every screen in the app are as they were (rule 1).
