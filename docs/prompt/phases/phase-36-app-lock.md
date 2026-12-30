# Phase 36: App lock and hidden amounts

Goal: someone who picks up the phone cannot open the books, and the amounts can be hidden with
one tap before the screen is shown to someone else.

Proposed on 2026-12-28 and asked for by the user the same day. Decisions 51 to 54
(`decisions.md`) are ticked before it starts. All it adds are settings of the device: no table,
no migration, no new local database version, and no row of any book changes. It needs Phase 35:
its backup rules and its list of what a backup file holds. This phase does not encrypt the
database: that is left out on purpose.

This phase changes the Expense Tracker, so it names what rule 1 lets it change: one more button
in the top bar (an eye, 36.6) and dots in place of amounts while that switch is on. With the
lock off and the switch off, the cash book is as it is today.

### 36.1 What is there today

- Nothing locks the app: `BootApp` (`lib/boot.dart`) builds `CashFlowApp` and the books are on
  the screen. `MainActivity` is a plain `FlutterActivity` with two method channels and no flag
  on its window. Device settings are in `SettingsController`, over `SharedPreferences`.
- Amounts are written with `Fmt` (`lib/core/utils/formatters.dart`): about 1,070 times on
  screens and 210 times in reminder texts, papers and PDFs. So they are hidden in named places
  (36.6), not inside `Fmt`: a paper with dots in it is worse than an amount left on a screen.

### 36.2 The lock

- Settings gets a group "App lock" above "Data": App lock, Lock after, Fingerprint or phone
  lock (Android), Change PIN, Hide in recent apps (Android), Hide amounts. The lock is off
  until the person turns it on there (decision 53).
- Turning it on asks for a PIN of 4 to 8 digits, twice. Under the switch: "Keeps Cash Flow
  closed to someone who picks up this phone. It does not encrypt your books."
- Android, with the default of decision 51: fingerprint, face or the phone's own PIN or pattern
  opens the app, and the app PIN is the second way in. `local_auth` asks Android; the app
  learns only yes or no. The web: the app PIN only, because `local_auth` has no web version
  (https://pub.dev/packages/local_auth, read on 2026-12-28).
- It locks at every start, and when the app comes back after being away longer than "Lock
  after": At once, 1 minute (the start value) or 5 minutes. Away is `paused` or `hidden`, heard
  as `UpdateCheck` hears a return. `inactive` (a permission question, the shade) is not away.
- The lock is drawn over the whole app in the `builder` of `MaterialApp.router`
  (`lib/app.dart`), above `GuideHost`. It is not a route: a half filled form and the place a
  notification asked for are still there when it opens. While it is up, nothing under it is
  drawn or read out, the keyboard is closed, `Ads.covered` is true, and Back leaves the app.
- It shows the app's mark, "Cash Flow is locked", the PIN pad, on Android "Use fingerprint or
  phone lock", and "Forgot PIN?". No name, no account, no amount.
- Five wrong PINs: a wait of 30 seconds, doubling up to 15 minutes, kept over a restart. Wrong
  tries never erase anything. Turning the lock off and Change PIN ask to unlock first. Sync,
  reminders and pushes go on under the lock: it closes the screen and stops nothing.
- Traps: the phone's own prompt can send the app to `paused`, and coming back from it must
  not lock again. The camera, the file picker and the share sheet take the app away too. No
  amount may show before the lock: `SettingsController` is ready before `CashFlowApp` is built.

### 36.3 What the default of decision 51 changes on Android

- `MainActivity` becomes a `FlutterFragmentActivity`; its channels stay. `AndroidManifest.xml`
  gets `android.permission.USE_BIOMETRIC`. The launch theme must be an AppCompat theme, or the
  app crashes on Android 8 and lower (https://pub.dev/packages/local_auth_android, read on
  2026-12-28). The four `styles.xml` files use `@android:style/Theme.Light.NoTitleBar` and
  `Theme.Black.NoTitleBar` today: after the change the start must look as it does now.
- It needs Android 7 or later. What it adds to the download is not known: it is measured
  before anything else is built (`tool/android_size.sh`) and given in the hand-over.
- The PIN is kept as a salted hash with many rounds, made with `crypto`. The app already
  carries that package through others; decision 51 names it in `pubspec.yaml`.

### 36.4 A forgotten PIN (decision 52)

- The default: a forgotten PIN never erases anything, and the lock is offered only where there
  is a way back in. The ways back:
  1. Android: fingerprint, face or the phone's own lock opens the app, and Change PIN then
     asks for no old PIN.
  2. Signed in: "Forgot PIN?" asks to sign in with Google again. The same account opens the
     app and asks for a new PIN. It needs the internet.
- Where there is neither (not signed in, on the web or on a phone without a screen lock), the
  switch stays off and says: "Sign in with Google first, so that a forgotten PIN cannot shut
  you out of your books."
- Trap: `CloudSync._adopt` empties the device when another account signs in. From the lock
  screen another account is signed out again with nothing changed, and the books stay, locked.
  On the web a sign in can load the page again: the question is kept, as `pendingJoin` is.
- If the way back goes: signing out turns the lock off where the phone's lock is no way back,
  and a phone whose screen lock was removed says so once after the next PIN. With no way in,
  the lock screen says so and touches nothing: the books stay on the device.

### 36.5 Where the PIN is, and what a restore does

- The PIN is stored nowhere. Its hash and the other lock settings are in `SharedPreferences`
  through `SettingsController`, on this device only. No table holds them, so they never sync.
- They are never in a backup file: the `settings` list of Phase 35 is exact and has no lock
  key. Android's own backup does not hold them: the rules of Phase 35 name the database only.
  If the settings file is in those rules when this phase starts, stop and ask.
- A restore brings no lock and takes none away. On a new phone the books open without a lock
  until it is turned on there. On this phone a restore leaves the lock as it is, and so does
  Delete all data. Delete account clears it (`SettingsController.eraseAll`).
- Privacy: in `lib/core/legal/privacy_policy.dart` the sentence on the device's own security
  names the app lock, says it does not encrypt, and says a fingerprint stays with the phone.
  `web/privacy/index.html` is rebuilt. Nothing new leaves the device: the Play Store form stays.

### 36.6 Hidden amounts

- One setting of the device, on Android and the web. Its switch is in Settings and, as an eye,
  in `AccountActions` (`lib/ui/home/widgets/account_actions.dart`), in every account's top bar.
  One tap hides and one tap shows, with or without the lock: it is a curtain against a glance.
- Hidden means four dots, "••••", whatever the amount, in the colour the amount had.

| Place | With Hide amounts on |
| --- | --- |
| Totals of the cash book's screen: `CashBar`, `SummaryPanel`, the In and Out of a day in `EntryList` | Dots. A chart keeps its bars and loses its numbers |
| Rows of the cash book: the amount and "Bal" in `EntryTile`, wherever that list is drawn | Dots |
| Balances in the list of accounts (`account_switcher.dart`) | Dots |
| The first screen of every other type (`lib/ui/<type>/<type>_home.dart`): its totals and the amounts in its rows | Dots |
| A screen opened from there: a form, an entry's details, a person's page, a report | Shown |
| Papers, PDFs, CSV files, backup files, a message the person sends | Shown, always |
| Notifications | 36.7 |

- One helper beside `AmountText` in `lib/ui/widgets/common.dart` does it. It watches the
  setting itself, as `SummaryPanel` watches the currency, so every amount turns at once.
  `AmountText`, `BalanceText` and `StatTile` take it as an option. `Fmt` is not touched.
- It changes no data: every total is worked out as before. Something that later shows amounts
  outside the app (the widget of Phase 50) reads this setting and the lock.

### 36.7 Notifications and the recent apps picture

| Notification | Lock on, or amounts hidden |
| --- | --- |
| A reminder (`Reminders`, `goal_notices.dart`) | Title "Cash Flow", text "Something is due. Open the app to see it." |
| A change in a shared account, written by the app (`CloudSync`, `todo_notices.dart`) | Title "Cash Flow", text "Something changed in a shared account." |
| A push while the app is closed | As today, with the account, the amount and the note: the Edge Function `notify-changes` writes it and Android shows it |

- The swap is made once, in `Notifier` (`lib/services/notifier.dart`): all the app's own
  notifications go through it. `Reminders._onChange` plans again when either setting changes.
- Under the App lock switch, for someone signed in: "Notifications about shared accounts can
  still show names and amounts. Turn them off under Notifications." The server is not changed.
- Recent apps, with the switch off: Android keeps a picture of the last screen, amounts and
  all unless they are hidden. The web has no such switch: a browser shows its tab as it likes.
- Hide in recent apps (decision 54), through a new method channel in `MainActivity.kt`:
  - Android 13 and later: `setRecentsScreenshotEnabled(false)`. Only that picture goes and
    screenshots still work (read on 2026-12-28:
    https://developer.android.com/reference/android/app/Activity#setRecentsScreenshotEnabled(boolean)).
  - Android 12 and lower: `FLAG_SECURE`. It also stops screenshots and screen recording of
    Cash Flow (https://developer.android.com/security/fraud-prevention/activities, read on
    2026-12-28). There the switch says: "On this phone this also stops screenshots."

### 36.8 What the user does, and what a session cannot check

- On a phone: fingerprint and the phone's own PIN open the app; the start looks as before; the
  camera, a backup file, the share sheet, Google sign in, an ad and a notification still work
  now that the activity is another kind.
- On a phone with Android 13 or later and on an older one: the recent apps picture, a
  screenshot, and a paper sent as a picture while the switch is on.
- Forgot PIN on a phone and in a browser, with the right Google account and with a wrong one.
- A session looks at the lock screen, the group in Settings and the dots, light and dark, and
  at the top bar at 320 wide: the account's name must still be readable beside the eye.

### 36.9 Tests

Only where a book could be lost, or shown to the wrong person (rule 9):

- the PIN: the right one opens, a wrong one does not, the saved value is not the PIN, and the
  wait after five wrong tries survives a restart;
- Forgot PIN with another account: no row is deleted and the lock stays;
- the lock cannot be turned on where no way back exists;
- a backup file made with the lock on holds no lock key, and a restore changes none;
- hidden amounts: a balance of 12,500 is not on the cash book's screen and is on its paper;
- with the lock on, `Notifier` gives out the plain text and not the amount.

### Acceptance criteria

- [ ] With the lock on, the app shows no account, name or amount at start or after the chosen
      time away, until the fingerprint, the phone's lock or the PIN opens it.
- [x] A form half filled before the lock is as it was after it.
- [x] In a browser the PIN alone opens the app, and five wrong PINs bring a wait of 30 seconds.
- [x] Not signed in, on the web or on a phone without a screen lock, the lock cannot be turned
      on. No way through a forgotten PIN deletes a row.
- [x] A cash book with a balance of 12,500 shows "••••" for its totals and rows after one tap
      on the eye, and 12,500 after the next. Its paper and its CSV file show 12,500 both times.
- [ ] With Hide in recent apps on, the picture is blank on both kinds of phone, and a
      screenshot still works on Android 13 and later.
- [x] With the lock on, a reminder reads "Something is due. Open the app to see it."
- [x] A backup file holds nothing of the lock, and a new phone starts without one.
- [x] With the lock and Hide amounts off, the Expense Tracker and every other type are
      unchanged (rule 1).

Two are open until they are seen on a real phone: the fingerprint and the phone's own lock (the first
line; in a browser it holds), and the recent apps picture. The steps are in `docs/checklists/whole-app.md`.
