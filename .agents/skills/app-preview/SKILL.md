---
name: app-preview
description: Turn a Flutter project into an interactive HTML preview page (the real app running as Flutter web inside a phone frame with device controls) for a CV or portfolio. Use when the user asks for an app preview, live demo, emulator page, portfolio demo, or says "اعمل معاينة للمشروع" / "حول المشروع لصفحة HTML".
---

# App preview

Output: `<publish_dir>/<slug>/` in one central preview repo: `index.html` (fixed shell) + `app/` (the real Flutter web build), plus `<publish_dir>/index.html` (gallery of all previews). Nothing is written inside the project except `build/web`, `lib/main_demo.dart`, `lib/demo/`, and `app-preview.json`.
`publish_dir` resolves in this order: `--out`, `APP_PREVIEW_PUBLISH_DIR`, `app-preview.json["publishDir"]`, `../app-previews` (relative to the project folder, i.e. a sibling folder). Use a relative path or env var, never a hard-coded personal path.
Talk to the user in Egyptian Arabic. Paths below are relative to this skill folder.

## Fidelity rules (the user's main requirement)

1. The screen inside the phone is the project's real widgets. Never redraw, restyle or imitate a screen in HTML.
2. Every look and behavior the real app has must be in the demo: splash, onboarding, animations, fonts, themes, languages and RTL, status bar style per screen, orientation, keyboard, loading/empty/error states, permission prompts, notifications, roles.
3. Nothing the app lacks may appear. No dark mode in the app means `darkMode: false`. A screen with no empty state gets no `empty` entry. Do not invent states, notifications or features.
4. Replace things only at the boundary: data sources, network, Firebase, native plugins. UI, state management, routing and validation stay the real code.
5. If something cannot match on web (a plugin, a map, a payment sheet, a platform view), tell the user before building, offer the closest option, and list it in the final report.
6. Do not change production behavior. All demo code lives in `lib/main_demo.dart` and `lib/demo/`. If real code must change (for example to inject a data source), show the change and ask first.

## Steps

### 1. Inventory (read the code, change nothing)
Collect, with the file that proves each item:
- routes and screens, and which need arguments (give sample arguments, or `"go": false`)
- theme modes, locales, user roles, allowed orientations (manifest, Info.plist, SystemChrome)
- status bar per screen (SystemUiOverlayStyle, AppBar theme, immersive mode)
- native splash (flutter_native_splash, launch_background.xml, LaunchScreen) and any Dart splash
- states each screen really renders
- permissions, biometrics, camera, local and push notifications and what tapping each one does
- dependencies with no web support, and any `dart:io` use that breaks a web build

Show the inventory as a short table and wait for the user's confirmation. Ask also: their role in the project, links, the public preview URL, and whether the project is confidential.

### 2. Demo entry
- Copy `template/preview_bridge.dart` to `lib/demo/`, add the `web` package, enable web if needed (`flutter create . --platforms=web`, then check the diff touches only web files).
- Write `lib/main_demo.dart` following `template/main_demo.example.dart`.
- Write fakes with realistic invented data. Never copy real user or client data. Fakes add a short delay so real loading states show, and obey `PreviewBridge.instance.screenState`; re-trigger the screen's load when it changes.
- Native-only calls go behind interfaces with web fakes: permissions and biometrics use `PreviewBridge.instance.ask(id)`; camera shows a sample image in the app's real camera UI.
- Add `PreviewRouteObserver()` to the navigator, or call `screen(id)` for routers and tabs without route names.

### 3. Config
Write `app-preview.json` in the project root from the inventory, using `template/app-preview.example.json` as the field reference. Delete every example entry that the project does not have. Status bar colors come from the code, not from guessing.
Set `slug` (folder name in the central repo, lowercase with hyphens), `previewUrl` (`https://<user>.github.io/app-previews/<slug>/`), and `confidential: true` if the project must never be published. `publishDir` overrides the output folder for this project only; prefer leaving it out and using the default or `APP_PREVIEW_PUBLISH_DIR`.
The first entry of `languages` and `roles` must be what the app starts with.
`tour` steps use: `go`, `quickLogin`, `role`, `lang`, `theme`, `state`, `notify`, `rotate`, `wait`.

### 4. Build and view locally
```
flutter analyze
pip install segno
python <skill>/scripts/build.py <project>
python -m http.server 8080 -d <publish_dir>
```
Open `http://localhost:8080/` for the gallery and `http://localhost:8080/<slug>/` for this app. `file://` does not work — always serve over HTTP.
Fix every error. The build stops if it finds something that looks like a secret or if `confidential` is true; remove it from the demo build, do not bypass the check. A Google API key from web Firebase config counts: the demo should not initialize Firebase at all.
The build regenerates `<publish_dir>/index.html` from each `<slug>/preview-meta.json`, so the local folder and the GitHub Pages site show the same gallery.

### 5. Verify before saying it is done
Open http://localhost:8080 (file:// does not work). Check and report each as pass or fail:
- launch from icon, native splash, Dart splash, onboarding, login
- every screen button, every state, language, theme, role, rotation
- keyboard typing in each form, every permission prompt and notification tap
- compare each screen side by side with the real app on an emulator or the user's screenshots; fix differences
If you cannot open a browser, say so and give the user this checklist. Never report an unchecked item as passing.

### 6. Publish and link
Ask before uploading anything. All previews live in one central public repo (GitHub Pages serves `<publish_dir>` at its root); push only `<publish_dir>` contents, never the app source.
- Update `<publish_dir>/README.md`: add/update a section for this project (name, Live Preview URL, local URL, source repo, status). The gallery `index.html` is auto-regenerated; the README is not.
- Add the Live Preview link to the project's own `README.md` (near top links/screenshots). GitHub READMEs cannot run the app in an iframe; use a link (and optionally screenshots/GIF).
- When the user approves, run `python <skill>/scripts/build.py <project> --push` to commit and push from `<publish_dir>`.
Compiled JavaScript can still be inspected. `confidential: true` stops the build before publishing; for a sensitive project, require the owner's permission, neutral names and fake data, or keep the preview local only.
