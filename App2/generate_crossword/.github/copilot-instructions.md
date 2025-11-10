## Purpose

This file gives AI coding agents the essential, repository-specific guidance to be productive quickly when editing or extending this Flutter crossword generator.

## Big picture (what to know first)

- This is a Flutter app (root `pubspec.yaml`) that generates crossword puzzles. The UI lives under `lib/widgets/*` and the app entry is `lib/main.dart`.
- Core puzzle model and logic: `lib/model.dart` (uses `built_value` immutable models) and `lib/isolates.dart` (background exploration / worker orchestration). The generator produces a `WorkQueue` stream used by the UI.
- State & orchestration: Riverpod v2 providers in `lib/providers.dart`. Many providers are code-generated (see `providers.g.dart`) and heavy work is moved to isolates/`compute` trampolines.

## Key files to reference

- `pubspec.yaml` — dependencies and assets; note `assets/words.txt` is the source word list.
- `lib/model.dart` — built_value models: `Crossword`, `CrosswordWord`, `Location`, `CrosswordCharacter`.
- `lib/providers.dart` — Riverpod providers (wordList, workQueue, puzzle, Size). Shows how to use `ref.watch(...select(...))` to minimize rebuilds.
- `lib/isolates.dart` — (read before changing generation logic) contains exploreCrosswordSolutions and worker interplay.
- `lib/widgets/*.dart` — UI widgets; `crossword_generator_widget.dart` and `crossword_puzzle_widget.dart` demonstrate Provider usage and `TableView` grid rendering (`two_dimensional_scrollables` package).

## Conventions & patterns

- Codegen: The project uses `built_value` and Riverpod code generation. Generated files: `lib/model.g.dart`, `lib/providers.g.dart`. Always run build_runner after changing annotated code.
- Providers: follow the suffix `Provider` and favor `ref.watch(p.provider.select(...))` or `ref.read(provider.notifier)` for actions. Long-running/CPU work must be offloaded to isolates using `compute` or the existing isolate helpers.
- Word list invariants: `wordList` provider lowercases and filters words to `^[a-z]+$` and length > 2 — any change to word handling must preserve that assumption.
- UI performance: grids use `TableView` with `TableViewCell`/`TableSpan` (two_dimensional_scrollables). Avoid rebuilding the whole grid; use `.select(...)` to pick a single cell's data.

## Build / dev / codegen commands (examples)

Run once to fetch deps:

```bash
flutter pub get
```

Generate code (models/providers):

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Run app (device/emulator):

```bash
flutter run  # or flutter run -d macos / -d chrome
```

Run unit tests (if/when added):

```bash
flutter test
```

## Integration points & external dependencies

- `assets/words.txt` — must exist and be listed in pubspec.yaml (it is). Word-loading is via `rootBundle.loadString('assets/words.txt')` in `lib/providers.dart`.
- Packages: `flutter_riverpod` (state), `built_value`/`built_collection` (models), `two_dimensional_scrollables` (grid UI), `riverpod_generator` + `build_runner` (codegen).

## Safety notes & gotchas discovered in code

- The generator enforces overlap constraints and returns `null` when a word cannot be placed. Tests or patches should preserve crossword validity rules in `model.dart` (the `valid` getter is strict).
- Heavy compute is expected to run off the UI thread (see `compute` trampoline helpers in `providers.dart`). When adding new CPU-bound code, use `compute` or isolate helpers rather than performing it synchronously in providers or widgets.
- UI assumes characters are single Unicode grapheme clusters (see `characters` package usage in `model.dart`). When altering word handling, preserve that approach (`.characters`).

## Small examples to copy/paste

- Efficient provider selection (see `lib/widgets/crossword_generator_widget.dart`):

  - Use `ref.watch(workQueueProvider.select((w) => w.when(...)))` to avoid rebuilding the whole UI for single-cell changes.

- Running codegen after editing an annotated provider or built_value model:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## What to ask the repo owner next

- Are there any target platforms/devices you prefer for testing (macOS, iOS simulator, Android emulator, web)?
- Do you want CI to run `build_runner` or keep generated files in git? (Currently generated files are present in `lib/` as part of normal development.)

---

If anything above is unclear or you want me to expand a specific section (examples for adding a new provider, how isolates are wired, or a mini-tutorial for safely changing `model.dart`), tell me which area and I'll iterate.
