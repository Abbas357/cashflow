# Phase 2: logos as SVG

Goal: the logo shows at once, with no image to download, and stays sharp at any size.

Confirm decision 2 in `decisions.md` before starting.

No database change in this phase.

### 2.1 The logo

- Redraw the app logo (`web/icons/Icon-192.png`: a blue wallet with gold coins on a green
  rounded square) as a small hand-written SVG. Flat shapes, no gradients, a few kilobytes at
  most.
- It is a close redraw, not a pixel copy. Show it beside the PNG at 32, 96 and 512 pixels for
  the user to compare before using it anywhere.

### 2.2 Where it is used

- **The web loading screen** (`web/index.html`): the SVG is written into the page itself, so
  the logo appears with the first bytes of the page and nothing else has to load.
- **Inside the app** (`BrandMark` in `lib/ui/navigation/app_menu.dart`, the startup screen in
  `lib/boot.dart`, the welcome dialog): drawn from the same SVG, the way decision 7 in
  `decisions.md` says SVG is drawn inside the app. Confirm that decision before starting.
- **The plain HTML pages** (`web/privacy/index.html`, `web/delete-account/index.html`): the
  same inline SVG in place of the PNG.

### 2.3 What stays PNG

- The launcher icons Android needs, and the icons in `web/manifest.json`, the favicon and the
  Apple touch icon, which browsers and phones require as PNG.
- The service worker (`web/sw.js`) and `tool/web_cache_bust.dart` keep working; update them
  only if a file they name changes.

### Acceptance criteria

- [ ] The web loading screen shows the logo without requesting an image file.
- [ ] The logo inside the app is sharp at every size it is used, in light and dark.
- [ ] The SVG has no gradients and is under 4 KB.
- [ ] The user has seen the redraw beside the original and accepted it.
- [ ] Installing the web app and the Android app still shows the right icon.
