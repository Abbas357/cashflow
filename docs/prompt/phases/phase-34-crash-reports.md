# Phase 34: Crash reports and anonymous counts

Goal: when the app breaks on someone's phone or in their browser, the user gets to know it, and
a few counts show how the app is used. No name, amount or note leaves a device for this.

Proposed on 2026-12-28 and asked for by the user the same day. Decisions 42 to 46 apply and are
ticked before this phase starts. It needs one cloud migration, the next free number, that
creates two tables and two functions (one of each if decision 42 picks a package); no local
table and no new local database version, since the counts live in the settings. It reuses the
install record (`InstallReport`, the table `installs`), and `appVersion` and the release routine
of Phase 33. Part a of Phase 33 is done first, so that the first reports are not the faults
already known.

This phase touches the Expense Tracker, as it does every type, in four ways that rule 1 lets
it name. An error that nothing caught is reported as well as logged; what people see when one
happens does not change. People who already use the app see one notice, once (34.4). Settings
gets a switch and more rows under Usage statistics. The sentence about counting in the Welcome
and in Help changes, and Help gets Send feedback. No screen, entry or total of the cash book
changes.

### 34.1 Catching an error

- Today nothing does. `lib/main.dart` is one `runApp`, no handler is set, and an error ends in
  a `debugPrint` or an empty `catch`. Only a failed start shows itself (`lib/boot.dart`).
- New `lib/services/crash_report.dart`, class `CrashReport`, set up in `lib/main.dart` before
  `runApp`. It takes `FlutterError.onError` and `PlatformDispatcher.instance.onError`, and the
  failed start in `boot.dart` calls it too. What Flutter did with the error before, it still
  does. Errors that the code catches today stay as they are and are not reported.
- Nothing is sent, and no cloud client is made, before the first screen (Phase 15): an earlier
  report waits in memory.
- One function builds what is sent, and nothing else may add to it:

| Field | What it is |
| --- | --- |
| `error` | The kind of error only: its type, such as `StateError`. Never its text |
| `stack` | The places in the code, at most 40 lines |
| `version`, `build` | `appVersion`; on the web also `UpdateCheck.buildId` |
| `platform` | `InstallReport.platform` |
| `device`, `os` | On Android the phone's model and Android version; empty on the web |

- Never sent: the text of the error (a database error's text holds the row being written, with
  its names, amounts and notes), what `FlutterErrorDetails` adds about widgets, the id of an
  account or a person, the random ID of the install record, anything of the Google account.
- The model and Android version come from `android.os.Build` over a small channel of the app's
  own in `MainActivity.kt`, as `com.finance.cash_flow/region` does. No package.
- Limits: the same error (type and first place) once in a run, five reports in a run, twenty a
  day. One that cannot be sent is dropped. An error inside `CrashReport` is swallowed.
- Traps. On the web a release build shortens every name, so a web report cannot be read as it
  is: the workflow builds with `--source-maps` and keeps the map as an artifact of the run,
  named by the build id and never published. On Android the stack is readable as long as the
  release is built without `--obfuscate`, as `tool/build.dart` builds today.

### 34.2 Where a crash report goes

As decision 42 is answered. With every choice, the function of 34.1 makes the Dart part of a report.

- **The app's own route (the default).** The migration creates the table `crash_reports` (a
  running number, the time and the fields of 34.1; no ID of any kind) and the function
  `report_crash`, built as `report_install` is in `0007_installs.sql`: row level security on
  with no policy, all rights revoked, `security definer`, granted to `anon` and
  `authenticated`. The function cuts each text to a fixed length, takes at most 500 rows a day
  and deletes rows older than 90 days. Sent with the cloud client the app has, only when
  `CloudConfig.enabled`. The Android download does not change.
- This choice does not see a crash below the Dart code (the engine, a package's Android part,
  memory running out) or a screen that stops answering. Those are read in Play Console, under
  Android vitals.
- **`firebase_crashlytics`.** Android only, so the web app sends no crash report (read on
  2026-12-28: https://pub.dev/packages/firebase_crashlytics). It needs `firebase_core` 5.1.0 or
  newer: the pin on 5.0.0 in `pubspec.yaml` goes up, and `firebase_messaging` with it.
  `Firebase.initializeApp()` stays in `Push.initialize`, after the first screen. Its Gradle
  plugin is applied only where `google-services.json` exists, as the Google services plugin is
  today (to check when the phase starts). The Android part of a crash is written by Google's
  library, and the app cannot cut it.
- **`sentry_flutter`.** Android and the web (read on 2026-12-28:
  https://pub.dev/packages/sentry_flutter), and a new company in the privacy texts. It brings
  `package_info_plus`. To check when the phase starts: its `beforeSend` passes only what 34.1
  built, with personal details, screenshots, replay, breadcrumbs and traces all off; and a web
  report is read with the source map sent to Sentry by a key kept as a GitHub secret.
- With either package (rule 14): measure with `tool/android_size.sh` before and after. If it
  adds more than decision 42 said, stop and ask.

### 34.3 The counts

- The list is decision 44. Its default is these seven, each a value from a fixed list:

| Count | Values |
| --- | --- |
| `version` | `appVersion` |
| `language` | The phone's language code, such as `ur` |
| `signed_in` | Yes or no (`CloudSync.signedIn`) |
| `first_entry` | Yes or no: something was written in the run in which the app was set up |
| `types` | The codes of the account types opened so far, such as `expense,debt` |
| `guides` | For each walkthrough seen, whether it was finished or skipped |
| `backup` | Yes or no: a backup file was saved |

- No count holds an amount, a number of entries, a name, a date or typed text.
- They are kept in `SettingsController`, beside `guideSeen`, and written where the thing
  happens: where `LedgerController` saves the last type, in `_finish` and `_skip` of
  `guide_layer.dart`, in `_export` of `backup_page.dart`. `first_entry` is read with
  `LedgerRepository.isEmpty` and does not change after the first run. An installation that was
  in use before this phase sends none for it.
- The migration creates the table `install_counts`: one row for an installation, its key the
  `id` of `installs` with `on delete cascade`. So "Delete this information" and deleting the
  account remove it through `delete_install` as that is today. The function `report_counts`
  writes the row, built as `report_install` is, and refuses a value that is not of its list.
- The function's list also holds two names that the app does not send yet, so that the
  phases which start sending them need no migration of their own: `shortcut`, yes or no
  (Phase 37), and `app_language`, a language code (Phase 41, only if its decision says yes).
  Neither is in the privacy texts until its phase sends it.
- `InstallReport` sends them as it sends the install record: after the first screen and when
  the app goes to the background, only if they differ from what was sent last, and only once
  the install record itself has arrived.
- Rule 2: until the migration is run the two functions do not exist. The call fails, nothing
  is shown, and it is tried again at a later start.

### 34.4 Settings, the notice and the Welcome

- `_UsageStats` in `settings_page.dart` gets a switch, "Send crash reports and usage counts",
  kept as a new setting beside `installStatsOff`. Off: no crash report and no count is sent
  from then on. Under it the rows show each count as it would be sent, as Random ID, Country,
  Currency and Device are shown today, and one line says what a crash report holds.
- "Delete this information" does what it does today and also turns the switch off. Turning
  the switch on again after that sends the install record again, with the same random ID.
- People who already use the app were told of four things only. So an installation set up
  before this phase sends nothing new until it has shown one notice, once, after the first
  screen and never over a walkthrough: what is now sent, "Never your name, amounts or
  entries", and two buttons, Turn off and OK. A dialog like `confirm` in `common.dart` will do.
- New installations read it in the Welcome: the sentence in `_OfflineNote` in
  `welcome_dialog.dart`, and the same sentence in the first answer of `help_page.dart`, change
  to the wording of decision 45.
- If decision 43 is answered "off until the person agrees": the switch starts off for everyone, and
  the notice asks instead, with No and Yes, on new installations too.

### 34.5 Send feedback

- A row "Send feedback" at the end of `HelpPage`. It opens the person's own email app, as
  `PrivacyPolicyPage` does, to the addresses in `privacyEmails`, with the subject "Cash Flow
  feedback" and a last line such as "Cash Flow 2.1.0, Android 14, Redmi 9A". They see that
  line and can delete it. The app itself sends nothing (decision 4 stands).
- WhatsApp is offered beside it only if decision 46 gives a number.

### 34.6 The privacy texts and the Play Store form

- `lib/core/legal/privacy_policy.dart`, with the wording of decision 45: the second line of "The
  short version"; the section "Usage statistics" (what a crash report and the counts hold,
  that neither holds a name, amount or entry, and the switch); the last line of "How long data
  is kept, and deleting it" (the counts go with "Delete this information"; a crash report has
  no ID, so it cannot be found for one person, and is deleted after 90 days); and
  `privacyUpdated`. With a package, "Who provides these services" names its maker.
- Then `dart run tool/make_privacy_html.dart` writes `web/privacy/index.html`, and
  `test/privacy_policy_test.dart` holds the two together.
- The hand-over lists the lines of Play Console's data safety form to change in the same
  release: under App info and performance, Crash logs and Diagnostics; under App activity, App
  interactions; each collected, not shared, for analytics, and one that people can turn off.
  It also says to look whether Device or other IDs covers the random ID. The form's own list
  is to check when the phase starts:
  https://support.google.com/googleplay/android-developer/answer/10787469

### 34.7 What the user does, and what a session cannot check

- The user runs the migration, releases Android by `docs/checklists/release.md` (Phase 33) and
  changes the data safety form in the same release. The web app goes out with the push.
- A session cannot see a report arrive from a real phone and cannot open Play Console. With a
  package it also cannot open that service's pages, and it has no `google-services.json`, so
  the user is the first to see whether a report arrives.
- The session asks the user to run the migration before the hand-over. Then it proves the
  app's own route from a local web build made to throw one error after the first screen (a
  build flag, never in a release). If the user cannot, the hand-over names this check as open.
- The hand-over gives the queries for the SQL editor of the cloud project: crash reports
  grouped by version, error and the top of the stack, newest first; and each count as a share
  of the installations. After two weeks the user reads both, with Android vitals beside them.

### 34.8 Tests

Few (rule 9), all on what leaves the device, with a `send` handed in as
`test/install_report_test.dart` does:

- a report built from a database error whose text holds "Ahmed", 12,500 and a note holds none
  of the three, and no field but those of 34.1;
- with the switch off, and after "Delete this information", an error sends nothing and the
  counts send nothing;
- the same error twice in a run is sent once, and the sixth error of a run is not sent;
- the counts hold only their fixed names and values, and a type code that does not exist is
  left out;
- an installation set up before this phase sends no count and no crash report until its notice
  was shown.

### Acceptance criteria

- [x] An error that nothing caught, in a release web build, becomes one report (with the default
      of decision 42, one row in `crash_reports`) with the fields of 34.1 and nothing else.
      (Tried with a local Postgres in place of the cloud. On the live cloud once the migration
      is run there.)
- [x] No report and no count holds a name, an amount, a note, the id of an account or a person,
      or anything of the Google account.
- [x] The counts of decision 44 arrive in `install_counts`, one row for an installation, and
      "Delete this information" removes the row.
- [x] The switch in Settings stops both, and Settings shows every count as it is sent.
- [x] People who already used the app see the notice once, and nothing new is sent before it.
- [ ] Send feedback opens the person's own email app with the version and the phone's model.
      (Seen in a browser, where there is no model. Open: the model and Android version on a
      phone.)
- [x] The policy in the app and `web/privacy/index.html` say the same, with the new date, and
      the hand-over lists the lines of the data safety form.
- [x] The migration only creates and runs twice without an error. A new app without the
      migration, and an old app with it, work as before (rule 2).
- [x] The Android download is the same before and after; or, with a package, the hand-over gives
      both numbers and decision 42 allowed the difference (rule 14). (No package. 21.32 MB
      before, 21.33 MB after: 13 KB of the app's own code.)
- [x] Unchanged: every screen, entry and total of the Expense Tracker and of every other type,
      the install record and its deletion, and the start time of Phase 15 (rule 1).
