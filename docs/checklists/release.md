# Before each Android update

Decision 41: internal test, the walk, then a staged release. Play Console Help describes
[testing tracks](https://support.google.com/googleplay/android-developer/answer/9845334) and
[staged rollouts](https://support.google.com/googleplay/android-developer/answer/6346149). Its words
were checked on 2026-12-29 through a web search, as the session could not open the pages: if a name in
Play Console differs, go by Play Console.

## Build

- [ ] `main` is what you want to release, and its last run on GitHub (Actions) is green.
- [ ] Raise `version:` in `pubspec.yaml` and `appVersion` in `lib/core/config/brand.dart` together. The number after `+` goes up every time, also for a second try.
- [ ] `flutter test` passes: it fails when the two differ.
- [ ] Build the app bundle with your own key, on your own computer.
- [ ] `CHANGELOG.md`, the last phase: the lowest Android version and the 16 KB result have not changed for the worse.

## Internal test

- [ ] Play Console, Test and release, Testing, Internal testing: create a release and upload the bundle. Up to 100 testers.
- [ ] Your own Google addresses are on the list of testers, and each phone has opened the opt-in link.
- [ ] Read every warning Play Console shows for the bundle. Above all: 16 KB pages, and phones that no longer get the app.
- [ ] Read the pre-launch report when it is there: crashes, and pictures that look wrong.
- [ ] Update phone A, which holds the released app with a book in it, and walk `whole-app.md`.
- [ ] Walk the lists of the types this update changed.
- [ ] A line in `findings.md` that says "stops me" stops the release.

## Release in steps

- [ ] Promote the same release to Production, as a staged rollout at 20%.
- [ ] After one day: Android vitals, crashes and not responding. Read new reviews.
- [ ] Also after one day: the crash reports of this version (`README.md`, Crash reports and usage counts).
- [ ] After two days, with nothing wrong: raise it to 100%. It does not rise by itself.
- [ ] A fault in Android vitals or from a person: halt the rollout. Nobody new gets it, but whoever has it keeps it.
- [ ] After a halt: mend it, raise the number after `+`, and start this list again.
- [ ] Write the version and the date at the top of `findings.md`.

## Never

- [ ] Never raise the lowest Android version (`minSdk`, now 24) without deciding it: phones below it get no more updates.
- [ ] Never send the APK that `tool/android_size.sh` makes to anybody: it is signed with a throwaway key.
