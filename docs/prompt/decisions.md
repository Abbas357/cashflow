# Decisions and your own steps

Read when a phase points here; not part of the standing rules.

## Decisions

All eight were decided by the user on 2026-12-19. A phase follows them as written. To change
one, edit it here before starting the phase it belongs to.

- [x] **1. The list of previous notes (Phase 1).**
  Not stored as its own table. Each note is already saved inside its entry, and entries already
  sync to Supabase. The list shown in the Notes field is worked out on the device from the
  account's entries.

- [x] **2. The logo as SVG (Phase 2).**
  "All logs appear convert svg" means the logos. The logo is redrawn as a close flat SVG, not a
  pixel-exact copy. The user sees it beside the original before it is used, and can reject it.

- [x] **3. Picking from contacts (Phase 4 onwards).**
  The phone's own contact picker. The app receives only the one person tapped, so it needs no
  contacts permission and no new Play Store declaration.

- [x] **4. Emails to the other person (Phase 4).**
  No automatic emails. Nothing is sent by email from a server, and no Gmail or other mail
  account is set up. The "Send a reminder" button (WhatsApp, text message, the phone's own
  email app, or copy) is how the other person is reached by hand.

- [x] **5. What the other person sees (Phase 4).**
  A push notification only, and only when the email entered for them belongs to a Cash Flow
  user. The debt does not appear inside their own app.

- [x] **6. Order of the account types.**
  The order in `Prompt.md`. Phases 6 to 13 can be reordered at any time.

- [x] **7. How SVG is drawn inside the app (Phases 2 and 3).**
  With the `flutter_svg` package. The logo and the eleven account type icons are `.svg` files
  in `assets/`.

- [x] **8. Types that are not built yet, and the release.**
  On the `account-types` branch the Add account grid shows all eleven types, with the unbuilt
  ones dimmed and marked "Soon". The released app (the APK and the live web app, built from
  `main`) shows no account types at all until the end: `account-types` is merged into `main`
  once, by the user, after the last phase is Done.

## Approved packages

Already added to `pubspec.yaml` on 2026-12-19; both are pure Dart, with no Android or iOS code.
Any other new package still needs the user's yes (rule 13).

- `flutter_svg`: draws the SVG logo and account type icons (Phases 2 and 3).
- `timezone`: needed to set reminders for later on the phone (Phase 4).

## What you do yourself

The agent cannot do these; each phase's hand-over says which apply.

- Set up the cloud environment once, if phases run in the cloud (`Prompt.md`, "Running it in
  the cloud").
- After a phase that ran in the cloud, pull `account-types` on your computer and try it in the
  local web server: a cloud session cannot show you the running app.
- Run the phase's new SQL migration in Supabase (phases 3 to 13 each add one; phases 1 and 2
  add none). They can all be run at the end, before the merge: the app works without them.
- Deploy the new Edge Function that Phase 4 adds for push notifications to the other person.
  It uses the Firebase secret that is already set.
- Update the Play Store data safety form before the release, for other people's names, phone
  numbers and email addresses.
- At the end, merge the `account-types` branch into `main` and push `main`. That push publishes
  the web app. The agent only ever pushes `account-types`.
- Build and upload the Android release from `main` after the merge.
- To try the work on a real phone before the release, build an APK from `account-types`
  yourself; that build shows the account types, the released one does not.
