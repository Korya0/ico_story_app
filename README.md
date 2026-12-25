<p align="center">
  <a href="https://github.com/Korya0/ico_story_app">
    <img src="https://img.shields.io/github/forks/Korya0/ico_story_app" alt="forks" />
  </a>
  <a href="https://github.com/Korya0/ico_story_app/stargazers">
    <img src="https://img.shields.io/github/stars/Korya0/ico_story_app" alt="stars" />
  </a>
  <a href="https://github.com/Korya0/ico_story_app/commits/develop">
    <img src="https://img.shields.io/github/last-commit/Korya0/ico_story_app" alt="last update" />
  </a>
</p>

<p align="center">
  <img src="https://readme-typing-svg.herokuapp.com/?font=Inter&weight=800&size=50&center=true&vCenter=true&width=500&height=100&duration=4000&lines=ICO+STORIES+APP" alt="ICO Stories App" />
</p>

<p align="center">
  <a href="https://korya0.github.io/app-previews/ico-stories-app/">
    <img src="https://img.shields.io/badge/Live_Preview-314973?style=for-the-badge&logo=flutter&logoColor=white" alt="Live Preview"/>
  </a>
  <a href="https://www.linkedin.com/in/mahmoudk25/">
    <img src="https://img.shields.io/badge/LinkedIn-0077B5?style=for-the-badge&logo=linkedin&logoColor=white" alt="LinkedIn"/>
  </a>
</p>

---

## App Preview

<div align="center">

<img src="readme_assets/ico_bannar.jpg" width="100%" alt="App Banner" />

<br/>
<br/>

| | | |
|:---:|:---:|:---:|
| <img src="readme_assets/ico_1.png" width="200" alt="Screenshot 1"/> | <img src="readme_assets/ico_2.png" width="200" alt="Screenshot 2"/> | <img src="readme_assets/ico_3.png" width="200" alt="Screenshot 3"/> |

</div>

---

## Overview

**ICO Stories** is a Flutter mobile app that provides Arabic educational stories for children in a simple, kid-friendly reading experience. The app bundles local story content (PDF pages, audio, and cover images) and organizes it into clear categories so children can browse, read, and listen with ease.

> Note: This repository contains a sample/demo content set (not the full production library of stories, audio, or images).

## Key Features

<details>
<summary><b>📚 Educational Story Library</b></summary>
<br>

- Browse stories across 3 categories: **Character Stories**, **Educational/Values Stories**, and **Prophetic Biography (Sirah)**.
- Stories are organized by category for easy discovery.

</details>

<details>
<summary><b>📖 PDF Story Reader</b></summary>
<br>

- Read stories inside the app using a page-flip PDF reader.
- Clean reading layout focused on the story content.

</details>

<details>
<summary><b>🎧 Audio Playback</b></summary>
<br>

- Listen to story audio/nasheed where available.
- In-reader audio controls (play/pause, seek, and progress).

</details>

<details>
<summary><b>✨ Onboarding & Arabic UI</b></summary>
<br>

- Simple onboarding flow that introduces the app before entering the home screen.
- Arabic-first interface with RTL layout.
- Responsive UI with smooth animations.

</details>

<details>
<summary><b>📦 Local Bundled Content</b></summary>
<br>

- PDFs, audio files, and cover images are bundled as local assets.
- Works as a straightforward offline reading/listening experience for the included sample content.

</details>

## App Flow

- **Onboarding**: Introduces the app and saves onboarding completion locally.
- **Home**: Displays story categories and quick social links.
- **Stories List**: Shows the stories available in the selected category.
- **Story Reader**: Opens the story PDF; for supported categories, audio controls can be toggled while reading.

## Tech Stack

- **Framework**: Flutter (Dart)
- **Architecture**: Feature-first Clean Architecture (`core/` + `features/`)
- **State Management**: `flutter_bloc` (Cubit)
- **Dependency Injection**: `get_it`
- **Navigation**: `go_router`
- **PDF Viewing**: `pdfx`, `flutter_pdfview`, `page_flip`
- **Audio**: `audioplayers`, `just_audio`
- **Local Storage**: `shared_preferences`
- **UI/Utilities**: `flutter_screenutil`, `flutter_svg`, `animate_do`, `skeletonizer`, `url_launcher`, `logger`

## Project Structure (High Level)

```text
lib/
  core/        # shared constants, DI, router, services, styles, utils, widgets
  features/
    onboarding/
    home/      # categories, stories list, story reader, audio cubit
assets/
  audio/       # story audio (sample)
  pdf/         # story PDFs (sample)
  images/      # covers, labels, onboarding, app images
```

## Notes

- The app currently uses bundled local data sources for categories and stories.
- Some source text/assets may be sample content used for demonstration.

---

<div align="center">
Made with ❤️ by Korya
<br/>
<b>© 2026 ICO Stories App</b>
</div>
