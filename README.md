# Notice 101

A single-screen Flutter notice board for students. A notice expands in place, and the unread count updates as soon as a student opens it.

## Run locally

Use Flutter stable with Dart 3.12.2 or later in the Dart 3 series. The implementation was checked with Flutter 3.44.2 and Dart 3.12.2.

```sh
flutter pub get
flutter run
```

The Android and iOS runners are included. Tap **Notices** in the header to switch between English and Bangla. The theme follows the device's light or dark appearance.

```sh
dart run build_runner build
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

## Architecture

| Location | Responsibility |
| --- | --- |
| `lib/features/notices/domain` | Immutable notice entity and repository contract |
| `lib/features/notices/data` | Dio repository, JSON mapping, and an in-process HTTP adapter |
| `lib/features/notices/presentation` | Riverpod controller, filter and expansion behavior, screen and feedback widgets |
| `lib/features/notices/notice_providers.dart` | Repository injection contract and debug controls |
| `lib/core` | Composition root, local storage setup, shared colors and spacing |

The repository exposes list, single-read, and bulk-read operations. Dio dispatches the documented GET and POST routes to a local adapter. The adapter serves the 12 bilingual JSON records, tracks successful saves in memory, and persists the flags with SharedPreferences. The notice API runs entirely in the app. The device's connectivity status determines whether the mock responds with an offline error.

The controller snapshots the current state, updates the UI immediately, and serializes saves so a second tap cannot duplicate a write. On failure it restores the snapshot and offers Retry for the same operation. The unread list keeps an opened card visible until it is collapsed so its body can be read. A five-second GET delay follows the loading verification requirement. Saves take about half a second.

## Demonstrate the states

| State | How to show it |
| --- | --- |
| Loading | Launch the app or pull down to refresh. Skeletons stay visible for five seconds. |
| Notices and opened | Tap an unread notice. The body opens directly under the card, the New label disappears, and the unread count drops immediately. |
| Save rollback | In a debug build, tap **Notices** in the header and choose **Fail next save**. Open an unread card or choose **Mark all read**. The count rolls back and Retry repeats the save. |
| Empty board | Tap **Notices** and choose **Show empty response**. Choose **Restore normal response** to reload the seed data. |
| Category filters | Choose **Exams** or **Classes** to filter the list. The unread badge tracks the entire board. |
| Unread empty | Mark all notices read and choose **Unread**. |
| Fetch error | Switch the device offline and refresh, then reconnect and choose Retry. Alternatively, arm **Fail next load** and refresh. |
| Persistence | Mark a notice read, stop the app, and relaunch it. |

## Deliverables

| Requirement | Where to find it |
| --- | --- |
| Git repository with at least three meaningful commits | `notice101.bundle` in the submission folder. The history includes separate commits for the repository and mock API, the bilingual board and optimistic updates, and regression checks and evidence. |
| Clean analysis and formatted Dart code | `flutter analyze --no-pub` reported no issues. The formatting check reported zero changes across 16 Dart files. |
| Run instructions, key decisions, cuts, and follow-up work | [Run locally](#run-locally), [Architecture](#architecture), and [Scope decisions](#scope-decisions). |
| AI usage and individual prompts | [AI usage](#ai-usage) and [AI_PROMPTS.md](AI_PROMPTS.md). |
| Screenshots of each screen state at one phone size | [Screenshot index](#screenshots). |
| 30-second screen recording | [notice101-demo.mp4](evidence/notice101-demo.mp4). |

To open the Git bundle from the submission folder, run the following commands.

```sh
git clone notice101.bundle notice101
git -C notice101 log --oneline
```

### Screenshots

The app has one screen. Its screenshots and recording use the same 390 × 844 logical-pixel phone viewport rendered by Flutter.

| State | Screenshot |
| --- | --- |
| Loading | [01-loading.png](evidence/screenshots/01-loading.png) |
| Notice list | [02-notices.png](evidence/screenshots/02-notices.png) |
| Notice expanded inline | [03-notice-opened.png](evidence/screenshots/03-notice-opened.png) |
| Save failure and rollback | [04-save-rollback.png](evidence/screenshots/04-save-rollback.png) |
| Empty board | [05-empty.png](evidence/screenshots/05-empty.png) |
| Fetch error | [06-load-error.png](evidence/screenshots/06-load-error.png) |
| Unread filter with no results | [07-unread-empty.png](evidence/screenshots/07-unread-empty.png) |
| Bangla dark mode | [08-bangla-dark.png](evidence/screenshots/08-bangla-dark.png) |

### Test results

All seven tests passed when run directly in the headless Flutter engine. The tests cover loading latency, filters, inline expansion, rapid taps, single and bulk rollback and retry, refresh and offline recovery, Bangla dark mode, and restoring read flags with a fresh mock API instance and simulated storage. The workspace's socket restrictions block the standard `flutter test` launcher. The local cache also lacked a transitive Riverpod generator dependency, so full code regeneration remains to be verified after dependency resolution.

## Scope decisions

The brief supplies five sample rows. Those are included with spacing corrections in Bangla, with seven fictional entries added to reach 12. The Exams and Classes filters follow the wireframes. Swipe and undo and attachment chips were left out. With more time, the next step would be device-level testing of connectivity changes and text scaling in both languages.

## AI usage

Codex read the brief and wireframes, implemented the feature, and prepared the verification evidence. The user prompts are listed individually in [AI_PROMPTS.md](AI_PROMPTS.md).
