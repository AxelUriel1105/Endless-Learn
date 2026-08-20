<p align="center">
  <img src="assets/icon/app_icon_1024.png" width="120" alt="Endless Learn logo" />
</p>

<h1 align="center">Endless Learn</h1>

<p align="center">
  A native Flutter study app built to remove every point of friction between an AI-generated question set and an actual study session.
</p>

---

## Overview

Endless Learn is a mobile quiz app for exam and certification prep. It is built around a single idea: open the app, answer a question, get instant feedback, move to the next one — no deck-building, no adding cards one by one, no setup cost before a session can start.

Instead of a proprietary card editor, the app's native input format is a JSON array — the exact shape an LLM produces when asked for practice questions. Paste it in, and the app is immediately ready to quiz you on it. Everything runs and persists fully offline once a question bank is loaded.

Built and used daily for real exam prep (AWS Certified Cloud Practitioner), running natively on a Samsung Galaxy S24 Ultra, and responsive across other Android screen sizes.

## Why I Built This

**Situation.** I was studying for the AWS Certified Cloud Practitioner exam and using an LLM to generate practice questions on demand — a fast way to get exam-style content for any domain, on request. Mainstream flashcard tools (Anki, Quizlet-style apps) assume a different workflow entirely: cards are added one at a time through a form, or imported through rigid CSV templates that don't map cleanly to LLM output. Turning a single AI response into a usable study session meant 15–20 minutes of manual re-entry before I could answer a single question.

**Task.** I needed a tool that treated "a batch of AI-generated questions" as a first-class input, not an afterthought — one that opened directly into an active question, so I could use short, unpredictable windows of downtime (a commute, a line at the store, a five-minute break) with zero setup cost per session.

**Action.** I designed and built Endless Learn as a Flutter app where a single interaction takes you from AI output to studying: paste the raw JSON, tap load. The app parses and validates it on-device, persists it locally, and immediately serves a random question with shuffled answer order, instant correct/incorrect feedback, a skip action, and a one-tap link to a learning resource for every question. Tags embedded in the JSON double as an in-app category filter, so one large AI-generated bank can cover several exam domains at once.

**Result.** Loading a new 150–200 question batch — a realistic month of certification prep — now takes under a minute: one AI prompt, one paste. Hand-entering the same volume through a conventional flashcard UI, at a conservative 45–60 seconds per card, runs 2–3 hours. That's 2–3 hours of pure data-entry time reclaimed every month — and, more importantly, it removed the setup friction that was the actual reason those commute and downtime windows weren't being used for studying in the first place.

## Features

- **Instant start** — launches directly into an active question when a bank is already loaded; no home screen, no menu to navigate first.
- **Paste-to-load** — a JSON array in, a ready-to-study session out. Supports both replacing and merging into the existing bank.
- **Immediate feedback loop** — question → answer → evaluation → next, with no requirement to answer correctly to proceed.
- **Shuffled answer order** — options are re-randomized every time a question is served, including repeats, so position can't be memorized as a shortcut.
- **Skip** — move past a question without registering a right/wrong answer.
- **Contextual learning link** — every question can carry a `learning_url`; the "Learn" action is available whether the answer was right, wrong, or skipped.
- **Category filtering** — tags in the source JSON become an in-app filter, so a single bank can span multiple topics or exam domains.
- **Session stats** — a lightweight correct/incorrect counter, visible at a glance.
- **Scrollable, overflow-safe layout** — a visible scrollbar handles questions or answer sets too long to fit on screen.
- **Offline-first** — the question bank, filters, and stats persist locally on-device; no backend, no network dependency to study.
- **Built-in prompt template** — a ready-to-copy LLM prompt (in-app and in `assets/data/ai_prompt.txt`) that standardizes AI output to the app's schema.

## Tech Stack

- **Flutter / Dart** — single codebase, native Android target; UI tuned for a Samsung Galaxy S24 Ultra AMOLED display with a responsive layout for other screen sizes.
- **State management** — a single `ChangeNotifier` controller (`QuizController`) driving the UI via `ListenableBuilder`; no external state management dependency, a deliberate choice for a codebase this size.
- **Persistence** — `shared_preferences`, fully local to the device.
- **`google_fonts`** — typography (Inter).
- **`url_launcher`** — opens the contextual learning resource.
- **`flutter_launcher_icons`** — generates the app icon and Android adaptive icon from a single source image.

## Architecture

```
lib/
  models/question.dart               Question model + validation
  services/storage_service.dart      Local persistence (SharedPreferences)
  services/question_repository.dart  In-memory bank, tag filtering, non-repeating random draw
  state/quiz_controller.dart         App state (ChangeNotifier) — the one source of truth the UI reads
  theme/app_theme.dart               Light/dark theme and color palette
  screens/quiz_screen.dart           Main quiz loop
  screens/load_screen.dart           Paste-to-load + bank management + AI prompt
  widgets/                           OptionTile, StatsBadge, TagFilterSheet
assets/
  data/ai_prompt.txt                 Reusable prompt template for generating question batches
  data/sample_questions.json         Example bank for a first run
  data/lotes/                        Saved question batches (e.g. per certification domain)
  icon/                              App icon source (SVG) and generated PNGs
```

## Question Format

```json
[
  {
    "id": 1,
    "question": "What is the capital of France?",
    "options": ["Madrid", "Paris", "Rome", "Berlin", "Lisbon"],
    "correct_answer": "Paris",
    "learning_url": "https://en.wikipedia.org/wiki/Paris",
    "tags": ["geography", "capitals"]
  }
]
```

- `options` — 2 to 6 answers (5 is the sweet spot the prompt template targets).
- `correct_answer` — must match one option **exactly**.
- `learning_url` — optional; without it, the "Learn" action simply doesn't appear for that question.
- `tags` — optional; drives the in-app category filter.

The prompt used to generate this format from any LLM ships with the app (`assets/data/ai_prompt.txt`, also visible in the Load screen).

## Getting Started

The Dart source (`lib/`), `pubspec.yaml`, and assets are platform-agnostic and included as-is. The native Android scaffolding (`android/`) is Flutter-generated and environment-specific, so it isn't checked in — generate it locally:

```bash
flutter create . --platforms=android --org com.yourname
flutter pub get
dart run flutter_launcher_icons   # applies the app icon from assets/icon/
```

Run on a connected device:

```bash
flutter run --release
```

or build a standalone APK:

```bash
flutter build apk --release
# output: build/app/outputs/flutter-apk/app-release.apk
```

> **Note:** if your project directory and your Flutter/Android SDK installs live on different drives (Windows), disable Kotlin's incremental compiler in `android/gradle.properties` (`kotlin.incremental=false`) — cross-drive incremental caching is a known source of Kotlin daemon failures.

## Roadmap

- Cross-device sync for the question bank (currently local-only by design).
- Per-category performance stats, beyond the current session counter.
- A "missed questions only" review mode.

## License

Personal project, shared as a portfolio/reference piece. No license file included yet — reach out before reusing substantial parts of it in another project.
