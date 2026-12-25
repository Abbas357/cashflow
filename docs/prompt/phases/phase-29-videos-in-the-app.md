# Phase 29: Videos in the app

Goal: somebody who does not know what to do next presses one button and watches the video of the
very account they have open, without leaving Cash Flow.

Asked for by the user on 2026-12-25: the videos of Phase 28 go on YouTube and are shown in the app.
Approved the same day, with decision 32 in `decisions.md`. No local table and no new
migration: it reads `how_to_videos` (0028), which the user fills. Reuses Help, `EmptyState` and the
**?** button of Phase 27.

### 29.1 Where a video is offered

- **The empty screen** of a new account: **Watch the video**, beside **How to use it**
  (`EmptyState(help: true)`, so written once for every type).
- **Help**, opened by **?**: on top, a card with the video of the open account's type, and under it
  the general one. At the end of Help, **All videos**: the 20 in the order of the Add account grid.
- Nowhere else. Nothing plays, and nothing is fetched from YouTube, before the person presses.
- Somebody who can only view an account gets the videos too.

### 29.2 Which video

- The row of `how_to_videos` whose `code` is the code of the type; `cashflow` is the general one.
- The address may be any of YouTube's kinds: `watch?v=`, `youtu.be/`, `/shorts/`, `/embed/`, with or
  without more behind it. From it comes the id: exactly 11 letters, digits, `-` or `_`.
- **No id, no button.** The placeholders of 0028 have none, so a type whose address is not yet
  replaced shows no video, and nothing that looks broken.
- The list is read with the app's publishable key, signed in or not, after the first screen is up
  and at most once a day (once an hour while a row still has a placeholder). It is kept on the device, so the buttons are there without internet.
- If the table is not in the cloud, or the answer is an error, the list kept before stays and
  nothing is said (rule 2).
- An address the user replaces in Supabase reaches everybody within a day, with no new version of
  the app.

### 29.3 The player

- A page of its own, "How to use Rent and Tenants", with the video upright (9:16), as large as the
  screen allows: the full width of a phone; on a computer in the middle, as high as the window.
- It starts when the page opens, with sound, because the person asked for it. Where the browser
  refuses, YouTube's own play button is there.
- YouTube's own controls, subtitles and full screen. Its address is `youtube-nocookie.com`.
- Under it: "The voice in this video is made by a computer." (the licence of the voice asks for it),
  and **Open in YouTube**.
- Leaving the page, or Back, stops the video at once. The account behind it is as it was.
- Without internet: "The video needs internet." with **Try again**, and the written help under it.
- A video that was taken down, or may not be shown elsewhere, shows YouTube's own message, and
  **Open in YouTube** still works.
- No ad banner on this page.

### 29.4 How it is built

- On the web a plain YouTube frame. On a phone the same page in a web view. `webview_flutter` and
  `web` are already in the app, brought by other packages; they are only named in `pubspec.yaml`
  (decision 32), so the app does not grow by a player. `youtube_player_iframe` is no longer
  maintained since November 2026.
- On Windows, macOS and Linux the button opens the browser.
- YouTube refuses a frame that does not say which site it is on ("Error 153"). A web view says
  nothing by itself: the page in it is given an address of its own. Look for this first on a real
  phone.
- The player is loaded as its own part (`lib/ui/parts.dart`), so the first download does not grow.
- One file for the list (read, keep, id from an address) and one for the page.

### 29.5 Privacy

- Playing a video tells YouTube the device's internet address and which video, as on any page with
  a YouTube video. Nothing of an account goes there. The privacy policy (the page in the app and
  `web/privacy/index.html`) says so.
- The hand-over says what to answer in the Play Store data safety form.

### 29.6 Tests

- One file: the id from each kind of address, from a placeholder and from nonsense.

### Acceptance criteria

- [x] A new account of each type offers its video when its address is a real one, and offers nothing
      when it is a placeholder.
- [x] Help shows the video of the open account's type first, then the general one, then all.
- [x] The video plays inside the web app, in the middle on a computer and at full width on a phone,
      in light and dark.
- [x] Before a press, nothing is asked of YouTube (looked at in the browser's network list).
- [x] The app works as before without internet, and with a cloud project that has no
      `how_to_videos`.
- [x] An address changed in Supabase is used without a new version of the app.
- [x] The line on the computer voice is under every video.
- [x] The first download of the web app has not grown by more than a few kilobytes.
- [x] Nothing changed in any table, in sync or in an existing account.
