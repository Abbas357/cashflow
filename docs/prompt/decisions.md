# Decisions and your own steps

Read when a phase points here; not part of the standing rules.

## Decisions to confirm

The prompt makes a default choice for each of these. Tick one to accept it, or write the change
under it. A phase that needs an unticked decision asks before it builds.

- [ ] **1. The list of previous notes (Phase 1).**
  Default: not stored as its own table. Each note is already saved inside its entry, and entries
  already sync to Supabase, so notes reach a new phone after sign-in today. The list shown in
  the Notes field is worked out on the device from the account's entries. A separate table
  would be a second copy that can drift: it could show notes whose entries were deleted, and two
  devices adding the same note offline would clash. Choose a separate table only if you want
  notes that stay in the list after all their entries are deleted, or one list shared across
  all accounts.

- [ ] **2. The logo as SVG (Phase 2).**
  "All logs appear convert svg" is read as "all logos". The current logo is a shaded picture, so
  the SVG is a close flat redraw of it, not a pixel-exact copy.

- [ ] **3. Picking from contacts (Phase 4 onwards).**
  Default: the phone's own contact picker. The app only receives the one person tapped, so it
  needs no contacts permission and no new Play Store declaration. The alternative, reading the
  whole contact list inside the app, needs the contacts permission.

- [ ] **4. How emails are sent for free (Phase 4).**
  Default: Gmail's own mail server, called from a Supabase Edge Function. It costs nothing and
  uses no email service company. It needs one Gmail account and an app password, saved once as a
  Supabase secret, and Gmail allows about 500 emails a day. Until that is set up, the
  "Send a reminder" button (WhatsApp, text message, the phone's email app) still works.

- [ ] **5. What the other person sees (Phase 4).**
  Default: they are told by push and email only. Showing the debt inside their own Cash Flow
  app, where they could confirm or dispute it, is a larger feature for later.

- [ ] **6. Order of the account types.**
  Default: the order in `Prompt.md`. Phases 6 to 13 can be reordered at any time.

- [ ] **7. How SVG is drawn inside the app (Phases 2 and 3).**
  Default: add the `flutter_svg` package and keep the logo and the eleven account type icons as
  `.svg` files in `assets/`. Flutter cannot draw SVG files by itself. The alternative with no
  new package is to redraw every icon by hand in code, which is slower to make and harder to
  change later.

- [ ] **8. Types that are not built yet.**
  Default: the Add account grid shows all eleven types from Phase 3, with the unbuilt ones
  dimmed and marked "Soon". The alternative is to hide a type until its phase is done. Because
  all work stays on the `account-types` branch until you merge it, people using the app see
  "Soon" tiles only if you release before every phase is finished.

## What you do yourself

The agent cannot do these; each phase's hand-over says which apply.

- Run the phase's new SQL migration in Supabase (phases 3 to 13 each add one; phases 1 and 2
  add none).
- Deploy a new Edge Function when a phase adds one, and set its secrets (for emails: the Gmail
  address and app password).
- Update the Play Store data safety form when a phase starts storing other people's names,
  phone numbers or email addresses (first in Phase 4).
- Merge the `account-types` branch into `main` and push `main` when you are happy to release.
  That push publishes the web app. The agent only ever pushes `account-types`.
- To try the branch as a real build before releasing, build it yourself from `account-types`.
- Build and upload the Android release.
