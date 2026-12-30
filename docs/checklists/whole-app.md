# The whole app, once for each phone

## The update

- [ ] Before it: write down the name and the balance of every account, and take a backup (Backup and restore).
- [ ] Install the new version over the one from Google Play. Do not remove the old one.
- [ ] Settings, at the end, shows the new version. Every balance is the same as written down.
- [ ] After the update to the version with crash reports, one notice says what is now sent, once, and not over a walkthrough. OK or Turn off closes it, and it does not come again.
- [ ] A reminder that was already waiting before the update still comes, and its tap opens the right account.

## Start and screen

- [ ] Close the app from the list of recent apps. Tap its icon: write down the seconds until the entries show.
- [ ] Nothing lies under the status bar or the navigation bar, upright and sideways, light and dark.
- [ ] The ad banner covers no button, no last line of a list and no field, and does not move what you are about to press.
- [ ] Settings, theme: light, dark and as the phone. The bars at the top and bottom change with it.
- [ ] Display size and Font size at the largest: every button can still be read and pressed.

## Back and the keyboard

- [ ] Back, as a button and as a gesture, closes one thing at a time: a dialog, a sheet, a form, the search, the menu.
- [ ] Back out of a walkthrough closes the walkthrough, not the app.
- [ ] Back on the first page leaves the app, and it opens again where it was.
- [ ] The keyboard never lies over the field being typed in, also in the last field of a long form.
- [ ] Turn the phone in the middle of a form: what was typed is still there.

## Google and two phones

- [ ] Sign in with Google. The first sync brings the books of that account, and nothing on the phone is lost.
- [ ] A change on one phone reaches the other within a minute or two, with a notification that says who did it.
- [ ] Save an entry in a shared account and leave the app at once with the home button: it still reaches the other phone.
- [ ] Tap that notification with the app closed: the right account opens.
- [ ] Airplane mode for ten minutes with a few entries on both phones: afterwards both show all of them.
- [ ] Delete an entry on one phone, wait until the other shows it gone, then Put back: it is on both again, once.
- [ ] Sign out and in again: the same books, the same balances, nothing twice.

## Backup, videos, leaving the app

- [ ] Make a backup, add an entry, restore that account: the entry is in Recently deleted and every balance is as before. Undo brings it back.
- [ ] Signed in, restore an account that is shared: the other person still has it, and sees the same balance.
- [ ] Android's own backup (the commands are at the end of this file): the book is back, once never signed in and once signed in; after signing in, nothing is lost and nothing is there twice.
- [ ] Send a backup to myself opens the phone's share sheet with the file. Restore it from there.
- [ ] Not signed in: the page warns that the books are only on this phone, until a backup was sent or exported.
- [ ] Open the app on two days with a new entry on each: Automatic backups lists both days.
- [ ] Help, How to use it, a video: it plays in its page, turns sideways, and Back stops it.
- [ ] Take a call, or open another app for five minutes, in the middle of a form: it is as you left it.

## Usage statistics and feedback

- [ ] Settings, Usage statistics, shows every count. Turn the switch off and on: it stays as you left it after the app is closed.
- [ ] Delete this information turns the switch off too. On again, it shows the same Random ID.
- [ ] Help, Send feedback, opens your email app with two addresses, a subject, and the version, the Android version and the model of this phone at the end.

## TalkBack, once

- [ ] With TalkBack on: add a Cash In, read the balance, open the entry, go back. Each button says what it does.
- [ ] A walkthrough can be read, followed and skipped with TalkBack.

## Known

- [ ] Known: with TalkBack, the rest of a form can be reached while a walkthrough asks for one field.

## Android's own backup, the commands

From [Test backup and restore](https://developer.android.com/identity/data/testingbackup), with the phone on a cable
and `adb` on the computer. Removing the app and installing it again does what a new phone does.

```
adb shell bmgr enable true
adb shell bmgr backupnow com.finance.cash_flow
adb shell pm uninstall --user 0 com.finance.cash_flow
```

Then install the app again, from the internal test or with `adb install`, and open it. Take a backup and send it to
yourself before this: if Android did not keep a copy, the book on the phone is gone.
