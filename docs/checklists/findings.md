# Findings

From Play Console: production version and date, lowest Android version, download size, crash rate, not-responding rate, warnings.

| Type | Phone | What I did | What happened | What I expected | How bad |
| --- | --- | --- | --- | --- | --- |
| Example: Shop | A, Android 9 | Pressed Charge with 2 milk on the ticket | The keyboard covered Done | To see Done | annoys |
| Sharing | Two devices, web app | Used the app signed in | "Syncing" kept turning for a long time | A short sync, by itself | annoys. Mended 2026-12-29 |
| Sharing | Two devices, web app | Invited the other device | The invitation showed only after a refresh | To see it at once | annoys. Mended 2026-12-29 |
| Sharing | Two devices, web app | Changed Can edit to View only for someone who had joined | It went back to Can edit, and the other device did not change | The new role to stay and to show at once | wrong. Mended 2026-12-29 |
| Sharing | Found while mending, not on a phone | Shared an account that already had entries | Entries older than the other device's last sync did not arrive, so its balance was wrong | Every entry | wrong. Mended 2026-12-29 |
| Every type | Recorded in Phase 32, web app | Closed or reloaded one of two tabs in the middle of a save | Every other tab stayed at "Opening your books" until all were closed | The app to open | stops me. Mended 2026-12-29 |
| Every type | Recorded in Phase 32, web app | Closed the only tab as soon as "Backup restored" showed | The old book was there again | The restored book | wrong. Mended 2026-12-29 |
| Sharing | Found by reading the code, not on a phone | Closed the app within 10 seconds of saving an entry | The entry could wait on the phone until the app was opened again | To see it on the other phone soon | annoys. Mended 2026-12-29, to try on two phones (`whole-app.md`) |
| Every type | Found in Phase 34, web app in a headless browser | The connection dropped while the database's worker file (`sqflite_sw.js`) was fetched, then pressed Try again | It stays at "Opening your books" until the page is reloaded. The build before Phase 34 does the same | The app to open | stops me until a reload. Not mended |
| Every type | Found in Phase 38, in the picture run, not on a phone | With the screen reader's layer on: changed a setting in Settings, went back, pressed Cash Out | One Flutter error, "Null check operator used on a null value" in `_buildSemanticsSubtree`, and the page is not drawn in that moment. The build before Phase 38 does the same | The form to open | Not mended. To look at in Phase 47, with TalkBack on a phone |
