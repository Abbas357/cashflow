# Phase 51: Speak an entry, hear an amount

Goal: a person says "five hundred petrol" and the entry form is filled in, ready to check and
save. Typing is not needed for a plain entry.

Held. It is built only when a test by the user on two or three cheap phones shows that the
phone's own speech recognition copes with spoken amounts in Urdu (51.2). Until then the
microphone on the phone's keyboard and the quick line of Phase 37 give most of this.

Proposed on 2026-12-28 and asked for by the user the same day. Decisions 97 (the package and the
microphone permission) and 98 (hearing an amount) apply: see "Decisions" in `decisions.md`. No
table, no migration and no new local database version. It reuses the quick line of Phase 37 part
b, which already turns a line such as "500 petrol" into an entry, and the translation files of
Phase 40. Android only. It touches the Expense Tracker in one place (rule 1): a microphone
button on that quick line. Nothing else there changes.

### 51.1 What it would build

- **A microphone button** on the quick line. A tap listens for one short phrase and puts the
  words into the line as text. From there on Phase 37's own reading takes over.
- **Said before the first use.** Android's own page says its speech service "is likely to
  stream audio to remote servers" (read on 2026-12-28):
  https://developer.android.com/reference/android/speech/SpeechRecognizer . So the first tap
  shows a note with Continue and Not now: the phone's speech service, often Google's, turns
  the voice into text and may send the sound to its maker; Cash Flow keeps no sound. The
  microphone permission is asked only after Continue.
- **On the phone where it can be.** The app asks the service to work with no connection
  (`RecognizerIntent.EXTRA_PREFER_OFFLINE`; whether the package passes it on is to check).
- **Amounts in words.** The quick line already reads digits with hazar, lakh and dhai (Phase
  37). A recogniser may also write a number as words (paanch sau), say saadhe teen hazaar for
  3,500, or answer in Urdu script. Only the forms on the user's list are added, to Phase 37's
  own reader and not to a second one. Anything unclear leaves the amount empty.
- **Always checked by the person.** Speech never saves. The form shows the amount large, with
  the note, and the person taps Save as for any entry.
- **The package** `speech_to_text` (7.5.0 on pub.dev on 2026-12-28) uses the phone's own
  recogniser and brings no model. Its page asks for `RECORD_AUDIO`, a `queries` entry for the
  speech service, and Bluetooth permissions for headsets, which are left out. Its size is not
  known: it is measured first with `tool/android_size.sh`, and asked again over 0.5 MB (rule 14).
- **Hearing an amount** is decision 98, and by default it is left out: after Phase 47 a
  screen reader already speaks every amount, and a voice of the app's own is one more package.
- **Privacy.** `lib/core/legal/privacy_policy.dart` and `web/privacy/index.html` gain a part
  "Microphone": used only after a tap on the button; the sound goes to the phone's speech
  service, which may send it on; Cash Flow keeps and sends no sound, only the text of the
  entry. The Play Store form is filled in again for the microphone (to check in Play's Help).

### 51.2 What the user does, and what a session cannot check

- **The test that starts this phase.** A session has no microphone. On two or three cheap
  phones, in the quick line, with the keyboard's microphone set to Urdu: say twenty amounts
  the way people say them, among them dhai, saadhe, sawa, paune, lakh and crore, in a quiet
  room, in a noisy place and with no connection. Write down exactly what appears each time.
  The user judges; a fair bar is 18 of 20 right on each phone. The list becomes the test file
  of 51.4.
- After the build, on the same phones: the note, Not now, the permission refused and then
  given, an entry spoken and saved, and the phone's own microphone light while listening.

### 51.3 What it must never do

- Send sound to a server, or let the phone's service do so, before the person has read the
  note and tapped Continue.
- Listen without a tap on the button, keep any sound, or ask for the microphone at the start.
- Save an entry that the person has not seen and confirmed, or guess an amount.

### 51.4 Tests

One small file (rule 9), since a wrong amount from speech is wrong money: each line of the
user's list gives the amount beside it, digits pass unchanged, an unclear phrase gives none.

### Acceptance criteria

- [ ] The user's test of 51.2 passed and is in the repository. Decisions 97 and 98 are ticked.
- [ ] The first tap on the microphone shows the note, and Not now asks for no permission.
- [ ] A spoken amount with a note fills the form, and nothing is saved before Save is tapped.
- [ ] A phrase with no clear amount leaves the amount empty.
- [ ] With the permission refused, the quick line works as before and the button explains.
- [ ] The privacy text, its web page and the Play Store form name the microphone alike, and
      the Android download was measured before and after.
- [ ] The web app has no microphone button. The Expense Tracker is otherwise unchanged, and
      every other type is unchanged (rule 1).
