# Cash Flow

An offline-first cash book in Flutter for Android and the web, synced to Supabase. It is live
and people have real data in it.

- **New features follow the build prompt in `docs/prompt/`.** Start at `docs/prompt/Prompt.md`.
  The rules for every phase are in `docs/prompt/rules.md`: read that file before building.
  One phase per conversation, on the branch `main`.
- **A large new request gets a written prompt first.** Add it to `docs/prompt/` and wait for
  the user's approval before building anything.
- **One branch: `main`.** All work is committed and pushed there (the user's instruction of
  2026-12-22); make no other branch. A push to `main` publishes the web app, so push only work
  that is finished and checked.
- **Commit messages are plain.** No `Co-Authored-By` line and no other attribution line.
- **Commits carry the owner's name, not Claude's.** Before the first commit, set `user.name` and
  `user.email` for this repository to the author of the last commit on `main`, and
  `commit.gpgsign` to `false` (a cloud session's signing key is not the owner's).
- **Look:** green palette, no gradients, bright in and out buttons, light and dark themes. No em
  dashes in any text, in the app or in the docs.
- **Flutter version:** the one in `.github/workflows/pages.yml`. If `flutter` is not installed
  (a cloud session), run `bash tool/cloud_setup.sh`.
