# Phase 1: the Notes field as a select menu that accepts new text

Goal: picking a note used before is as fast as a select menu, and typing a new one is as easy
as a text box, in one field.

The field is "Notes" ("What was it for?") in the Cash In and Cash Out form
(`lib/ui/entry/entry_form_page.dart`). Today it suggests at most 6 notes, only after typing,
and only when the typed text appears as one unbroken piece.

No database change in this phase, on the device or in the cloud.

### 1.1 Behaviour

- **Opens like a select menu.** When the field is tapped or focused, a list of notes used
  before in this account opens under it, most used first, before anything is typed.
- **Narrows on every keystroke.** Each key typed updates the list at once.
- **Loose search.** Every word typed must be found somewhere in the note, in any order and
  ignoring capitals. `milk shop` finds "Shop: milk and bread". `ele bil` finds
  "Electricity bill".
- **Best matches first.** Notes where a typed word starts a word come before notes where it is
  in the middle; after that, most used, then most recent.
- **Shows why it matched.** The matched parts of each note are in bold.
- **Picking.** Tap a note, or use the arrow keys and Enter, to fill the field with it. Esc
  closes the list. Picking moves on to the next field as it does today.
- **Not in the list: it is just text.** When nothing matches, the list closes and the field is
  a normal text box. Whatever was typed is saved as the note, and it shows up in the list the
  next time.
- The list scrolls, and holds more than the 6 items it is limited to today.
- The photo button inside the field keeps working.

### 1.2 One field, reused

- Build it as one widget in `lib/ui/widgets/` that takes the list of previous notes, so later
  account types use the same field for their notes.
- The matching and ranking is a plain function with no widgets in it, so it can be tested.

### 1.3 Where notes are stored

- See decision 1 in `decisions.md`. By default nothing changes: the note stays inside its
  entry, which already syncs, and the list is worked out on the device from the account's
  entries (`LedgerRepository.noteSuggestions`). Raise its limit so long-used accounts still
  find older notes.

### Acceptance criteria

- [ ] Focusing the empty field shows previous notes of the open account, most used first.
- [ ] `milk shop` finds "Shop: milk and bread"; `shop milk` finds it too.
- [ ] A word typed that is in no note closes the list, and saving keeps the typed text.
- [ ] A new note appears in the list the next time the form is opened.
- [ ] Arrow keys, Enter and Esc work on desktop; tapping works on a phone-width window.
- [ ] Tests cover the matching and ranking function.
- [ ] Saving an entry, the draft kept over a refresh, and the photo button work as before.
