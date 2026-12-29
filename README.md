# Karya (WIP)

> **Work in progress.** Karya is still being built: features and stored data can
> change, and there is no release yet. Export a backup before you update.

A Jira-style task manager with one board per project. Built with Flutter,
desktop first; also runs on the web, Android and iOS. Everything is stored on
the device: there is no account and no sync. *Karya* (कार्य) is Nepali for
"task" or "work".

![Board of a project in the dark theme](docs/screenshots/board.png)

<p>
  <img src="docs/screenshots/task.png" width="74%" alt="A task open next to the board, light theme">
  <img src="docs/screenshots/phone.png" width="22%" alt="The board on a phone">
</p>

## Features

- First steps on a new device: your profile, the theme and a first project, or
  a backup to continue with
- Home page with due tasks, recent work and all projects; with more than eight
  they become small tiles with a search, and the sidebar lists the recent ones
- Summary per project, with what open tasks still lack (assignee, due date,
  story points)
- Board with drag and drop and editable columns, backlog, sprints, list,
  summary, search
- Epics, stories, tasks, bugs and subtasks with priority, assignee, labels,
  story points, due date, reminder, links, comments and history
- Rich text descriptions and comments
- People with a profile, and per project a role: admin, member or viewer
- Labels per project, with a colour and a description; they can be merged
- Settings per project (details, people, labels, board columns), apart from the
  settings of the app (your profile, people, appearance, AI agents, backup)
- Undo for task changes (Cmd/Ctrl+Z)
- Checklists: a task cannot be done until every item of "Done when" is
  ticked, and each item can carry its proof (a result or a link)
- AI agents can do what you can do in the app, or suggest changes that you
  review on the board and accept in whole or in part
- Light and dark theme, keyboard shortcuts (press `?`)
- Export and import of all data as a file (App settings → Backup)

## Keyboard shortcuts

| Keys | Action |
| --- | --- |
| `C` | Create task |
| `/` or `Cmd/Ctrl+K` | Search |
| `1` to `5` | Summary, Board, Backlog, List, Project settings |
| `Cmd/Ctrl+Enter` | Save the text or task you are writing |
| `Cmd/Ctrl+Z` | Undo the last task change |
| `Esc` | Close the open task or dialog |
| `?` | Show the list in the app |

## Connect an AI agent

In the desktop app, turn on App settings → AI agents → Let agents connect,
choose your agent and follow the line above the box. There are instructions for
Claude Code, Codex, Gemini CLI, OpenCode, VS Code and Cursor. Any other agent
that supports MCP over HTTP needs the address and the header shown there.

An agent can do what a person can do in the app: read, create, edit, move and
delete tasks, comments, checklists, links, sprints, board columns, labels,
projects and people. Its changes happen at once, and the history of a task shows
its name. Only backup files and the agent access itself are left to you.

Ask it for suggestions when you want to look first. They appear as dashed cards
on the board and under Suggestions. An accepted suggestion can be undone as a
whole later; whatever was edited in the meantime is kept.

- Undo (Cmd/Ctrl+Z) also reverses an agent's last change of a task. Deleted
  projects, sprints, columns, labels, people and comments cannot be brought
  back, so keep a backup. Most agents ask you before they use a tool; the tools
  that delete are marked as such.
- The app must be open. The server only listens on this computer (port 47600),
  needs the secret from App settings, refuses requests from web pages, and is off
  until you turn it on. The secret is stored unencrypted in the local database
  and is not part of a backup.
- An agent may send what it reads to its AI provider.
- Proof is what the agent claims. Look at it before you rely on it.
- The server is part of the desktop app. The web and mobile apps have undo and
  checklists, but agents cannot connect to them.

The code is in `services/agent`: `agent_tools.dart` reads and proposes,
`agent_writes.dart` changes data, `agent_tool_definitions.dart` describes the
tools and `agent_server.dart` holds the protocol.

## Tech stack

Flutter 3.50.3 (stable), Dart 3.14.3. One code base for macOS, Windows, Linux,
web, Android and iOS. Exact versions of everything are in `pubspec.lock`.

| Package | Version | Used for |
| --- | --- | --- |
| `flutter_bloc`, `bloc` | 9.1.4, 9.2.3 | State management |
| `nested` | 1.0.0 | Combining providers and listeners |
| `equatable` | 3.0.0 | Comparing bloc events and states |
| `drift`, `drift_flutter` | 2.36.0, 0.3.1 | SQLite database on every platform, including the web |
| `path_provider` | 2.1.7 | Where the database file is stored |
| `freezed_annotation`, `json_annotation` | 3.1.0, 4.12.0 | Immutable models with JSON |
| `go_router` | 18.2.1 | Pages and web addresses |
| `flutter_quill` | 11.6.0 | Rich text for descriptions and comments |
| `flutter_local_notifications`, `timezone` | 23.2.0, 0.11.2 | Reminders |
| `file_picker` | 13.6.3 | Saving and opening backups |
| `url_launcher` | 6.3.3 | Opening links |
| `material_ui`, `cupertino_icons` | 1.14.0, 1.0.9 | Material widgets and icons |
| `intl`, `collection` | 0.20.3, 1.19.1 | Dates and list helpers |

For development: `build_runner` 2.17.2, `drift_dev` 2.36.0, `freezed` 4.0.3 and
`json_serializable` 6.15.2 generate code; `flutter_lints` 6.0.0 and
`flutter_test` check it. `bloc_test` 10.0.2 is there for bloc tests.

The font is Poppins, bundled in `assets/fonts` under the SIL Open Font License.
The agent server speaks MCP over HTTP and is written with `dart:io` only.

## Get started

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50.3 or a
newer version with Dart 3.14.3 or later. `flutter doctor` tells you what is
missing for each platform.

```sh
git clone https://github.com/iamavhishek/karya.git
cd karya
flutter pub get
flutter run -d macos      # or windows, linux, chrome, or a device ID
```

The generated code is in the repository, so this is enough. After changing a
Freezed model or a drift table, generate it again:

```sh
dart run build_runner build
```

Checks:

```sh
dart format lib test
flutter analyze
flutter test
```

## Build

| Platform | You need | Command | Result |
| --- | --- | --- | --- |
| macOS 12+ | Mac with Xcode | `flutter build macos --release` | `build/macos/Build/Products/Release/Karya.app` |
| Windows | Windows, Visual Studio with "Desktop development with C++" | `flutter build windows --release` | `build/windows/x64/runner/Release/` |
| Linux | Linux, `clang cmake ninja-build pkg-config libgtk-3-dev` | `flutter build linux --release` | `build/linux/x64/release/bundle/` |
| Web | – | `flutter build web --release` | `build/web/` |
| Android 7+ | Android SDK 37, Java 17 | `flutter build apk --release` | `build/app/outputs/flutter-apk/app-release.apk` |
| Google Play | the same | `flutter build appbundle --release` | `build/app/outputs/bundle/release/app-release.aab` |
| iOS 15+ | Mac with Xcode, Apple team | `flutter build ipa --release` | `build/ios/ipa/` |

Each desktop app is built on its own system. The macOS, web, Android (APK) and
iOS builds have been made; Windows and Linux have not been tried yet.

**macOS.** The app is not notarized. To give it to others, sign and notarize it
with your Apple developer account.

**iOS.** Put your Apple team in `ios/Flutter/Signing.xcconfig`, which git
ignores:

```
DEVELOPMENT_TEAM = ABCDE12345
```

To only check that it builds, no team is needed:
`flutter build ios --release --no-codesign`, or
`flutter build ios --simulator --debug`.

**Android.** Release builds are signed with the debug key, which is fine for your
own phone but not for a store. Follow
[Sign the app](https://docs.flutter.dev/deployment/android#sign-the-app) first.

**Web.** Upload `build/web` to any static host. Unknown paths must be answered
with `index.html`, because addresses have no `#`. For a subfolder, build with
`--base-href /folder/`. The host must send `.wasm` files as `application/wasm`.
To try a build on your computer, use `flutter run -d chrome --release`.

The app ID is `np.com.abhishekd.karya` on every platform. The Dart package
and the database file are still called `task_manager`. The version is in
`pubspec.yaml`.

## Structure

`lib/` is split by layer:

| Folder | Contents |
| --- | --- |
| `models` | Freezed models and enums |
| `services` | drift database and DAOs, agent server, notifications, files, router |
| `repositories` | One interface and implementation per area |
| `blocs` | One bloc per area; `helper` provides them to the app |
| `screens` | Pages, each with its own `widgets` |
| `widgets` | Shared widgets |
| `utils` | Theme, formatting, breakpoints, Markdown |

Widgets talk to blocs, blocs to repositories, and only repositories to the
database.

Rules that keep it easy to move to a backend later:

- Repositories return futures, never streams. After a successful write a bloc
  loads its data again, so replacing a repository implementation is enough to
  switch to an API. A load that fails shows a message with "Try again".
- A bloc never holds another bloc. When one needs to react to another,
  `blocs/helper/bloc_listeners.dart` listens to the first and adds an event to
  the second. Blocs that belong to one page are connected in that page.
- `analysis_options.yaml` is strict: missing types, `const` or `final` are
  errors.

## People and roles

There is no sign-in yet. "I am" in App settings → Your profile says who uses
this device; new tasks, comments and changes are recorded under that person.
Admins and members can get tasks, viewers cannot, and a project always keeps an
admin. Nothing else is limited: whoever uses the device can change everything.
Real limits need a backend that knows who is signed in.

## Good to know

- The database is at version 4. Older databases are upgraded when the app
  opens, and older backups can still be imported.
- Undo with Cmd/Ctrl+Z covers task changes since the app was started, not
  comments, columns, sprints or settings.
- Reminders: on the web and Linux they only appear while the app is open. On
  Android they can be a little late, because exact alarms are not requested.
- Web: `web/sqlite3.wasm` and `web/drift_worker.js` must match the `sqlite3`
  and `drift` versions in `pubspec.lock`. Replace both when upgrading.
- Web: with a screen reader active, the rich text editor does not accept
  typing (a flutter_quill limitation).

## License

[MIT](LICENSE). The Poppins font in `assets/fonts` has its own license, the SIL
Open Font License.
