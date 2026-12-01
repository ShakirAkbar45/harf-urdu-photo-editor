# Harf · حرف — Urdu on Photos

**A modern rebuild of a classic "write Urdu on your photo" Android app.**

**[Try it in your browser](https://shakirakbar45.github.io/harf-urdu-photo-editor/)** · **[Download the APK](https://github.com/ShakirAkbar45/harf-urdu-photo-editor/releases/latest/download/harf.apk)**

Many popular Urdu photo apps on Google Play were built in 2016–2019 and have not been updated since. They still work for some users, but they look dated, show heavy ads, ask for broad storage permission, and are at risk of being hidden or removed because they do not meet Google Play's current target API rules.

Harf is a demo project that shows what that kind of app looks like after a full modernisation: same simple idea, rebuilt from scratch in Flutter with Material 3, current Android requirements and a clean Urdu-first design.

<p align="center">
  <img src="screenshots/01-home.png" width="230" alt="Home screen">
  <img src="screenshots/03-colours.png" width="230" alt="Editor with colour panel">
  <img src="screenshots/06-editor-dark.png" width="230" alt="Editor in dark mode">
</p>

## Before vs after modernisation

| | Typical outdated app (2017–2019) | Harf (this rebuild) |
|---|---|---|
| Android target | API 26–28, flagged by Play Console | **API 36** (Android 16), min API 24 |
| Design | Old Holo / early Material, fixed layouts | **Material 3**, rounded cards, smooth animations |
| Dark mode | None | **Light, dark or follow system** |
| Photo access | Asks for full storage permission | **Android Photo Picker**, no storage permission on Android 10+ |
| Urdu text | One system font, broken joining on some phones | **4 bundled Urdu fonts** (Nastaliq, Gulzar, Naskh, Lateef), proper right-to-left shaping |
| Editing | Fixed position text | Drag, **pinch to resize, twist to rotate**, snap-to-centre guides, undo / redo |
| Styling | Colour only | Colour, **outline, shadow, background box**, opacity |
| Export | Low-resolution screenshot | **1080 px PNG**, save to gallery or share to WhatsApp / Instagram |
| Screen sizes | Phone portrait only | Edge-to-edge, adapts to phones and tablets |
| Ads & tracking | Full-screen ads, analytics SDKs | **No ads, no tracking, works offline** |
| Code | Old Java, no tests | **Flutter / Dart**, analyser clean, automated tests, CI build |

## Features

- Pick a photo from the gallery, take one with the camera, or start from a colour gradient
- Ready-made templates (Eid, Jumma, poetry, birthday, welcome)
- Urdu phrase library: greetings, everyday phrases and public-domain poetry by Allama Iqbal and Mirza Ghalib
- Multiple text layers, each with its own font, colour, outline, shadow, box and opacity
- Photo filters (mono, warm, cool, vintage), darken and blur sliders so text stays readable
- Canvas sizes for every platform: 1:1 post, 4:5 portrait, 9:16 story, 16:9 wide
- Undo / redo, duplicate, delete, "discard changes?" protection
- Settings with theme choice, privacy note and open-source licences

## Screenshots

| Home | Fonts | Colours | Export |
|---|---|---|---|
| ![](screenshots/01-home.png) | ![](screenshots/02-fonts.png) | ![](screenshots/03-colours.png) | ![](screenshots/04-export.png) |

| Home (dark) | Editor (dark) | Exported image (1080 × 1080) |
|---|---|---|
| ![](screenshots/05-home-dark.png) | ![](screenshots/06-editor-dark.png) | ![](screenshots/07-exported-image.png) |

## Tech stack

- **Flutter 3.50 / Dart 3.14**, Material 3 (`material_ui`)
- `image_picker` (Android Photo Picker), `gal` (save to gallery), `share_plus` (share sheet), `shared_preferences` (settings)
- Rendering and export with `RepaintBoundary` — the exported image is pixel-identical to the preview
- Text layers store position and size *relative* to the canvas, so designs survive aspect-ratio changes
- GitHub Actions builds the APK and the web demo on every push

```
lib/
├── main.dart                     app start, theme, font licences
├── theme.dart                    Material 3 colours (emerald + gold)
├── models/                       text layer, background, filters, canvas ratio
├── data/phrases.dart             Urdu phrases and templates
├── services/                     settings, save/share (Android + web versions)
├── screens/                      home, editor, settings
└── widgets/                      text layer renderer, text input sheet
```

## Run it yourself

```bash
flutter pub get
flutter run            # on a connected Android phone or emulator
flutter test           # run the tests
flutter build apk      # release APK in build/app/outputs/flutter-apk/
```

## Credits

Fonts: Noto Nastaliq Urdu, Gulzar, Noto Naskh Arabic, Lateef and Inter, all under the SIL Open Font License 1.1 (see `assets/licenses`). The sample sunset image in the screenshots was generated for this project.

## About

Built by **Muhammad Shakir** as a portfolio project. I help owners of older Android apps update them to meet Google Play requirements, or rebuild them with a modern design. If your app hasn't been updated in a few years, feel free to get in touch.

Code licensed under MIT.
