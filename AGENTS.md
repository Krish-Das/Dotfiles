# Conventions

## Module layout and naming

- One module per concept folder: `modules/<concept>/`.
- **Singleton** (state and logic): `<Concept>.qml` with `pragma Singleton`. Bare concept name, e.g. `Battery.qml`, `Audio.qml`, `Net.qml`, `NetSpeed.qml`, `Workspaces.qml`, `WindowCount.qml`.
- **Widget** (view): `<Concept><Role>.qml`, where `Role` says what the widget does: `Indicator`, `Icon`, `Switcher`, `Label`. Examples: `BatteryIndicator.qml`, `NetIcon.qml`, `WorkspaceSwitcher.qml`, `WindowCountLabel.qml`, `NetSpeedIndicator.qml`.
  - A widget may use the bare concept name only when the module has no singleton, e.g. `Clock.qml`, `ActiveWindows.qml`, `StatusArea.qml`.
- **JS model** (pure logic, no QML imports): `<Concept>Model.js`, importing it with `import "<Concept>Model.js" as Model`.
  - Its node test is the lower-camel model name + `.test.js`: `NetModel.js` → `netModel.test.js`.
- **QML logic scope** that needs QML APIs stays a `.qml` component marked `//@ pragma Internal`, e.g. `ActiveWindowsModel.qml`; do not rewrite it as JS.
- Top-level files are only the shell entry and composition:
  - `shell.qml` — entry point.
  - `Bar.qml` — bar composition.
- Shared directories:
  - `components/` — shared inline components (`Ui.qml` with `Ui.Icon`, `Ui.Label`).
  - `config/` — `Config.qml` singleton.
  - `theme/` — `Theme.qml` singleton.
- Keep modules separate when their concerns differ (e.g. `neticon` and `netspeed`). Do not merge folders just because they read from the same source.

## QML imports and lint

- Import project modules with `qs.*` URIs: `import qs.modules.workspaces`, `import qs.components`, `import qs.config`, `import qs.theme`.
- Do **not** handwrite `qmldir` files. Quickshell synthesizes them; real `qmldir` files in the tree break qmlls resolution through the vfs.
- For the shared inline components, use qualified access (`Ui.Icon`, `Ui.Label`). qmlls reports a false-positive `unused-imports` for that, so keep the plain inline directive on the import line:

  ```qml
  import qs.components // qmllint disable unused-imports
  ```

  Rules for the directive:
  - No prose in the trailing comment; it must be the directive alone. Write any prose on its own line above the import.
  - Do not use a multi-line `// qmllint disable` / `// qmllint enable` block.
  - Only add it where `qs.components` is actually used; remove dead imports instead of suppressing them.
  - Do not run `qmlformat` on files that rely on it without checking: qmlformat relocates trailing comments below the import and breaks the inline directive.

## Validation

- Pure JS model tests: run the test with node, e.g. `node modules/neticon/netModel.test.js`. It must print `ok` and exit 0.
- qmlls: `qmllint` exit code 0 is not proof of correct imports (it does not report `unused-imports` without the Quickshell vfs). Validate through `qmlls` with the synthesized vfs as build directory. There must be no `unused-imports` or `invalid-lint-directive` warnings on changed files.
  - `.qmlls.ini` in the repo is a symlink into Quickshell's runtime vfs; do not edit or replace it. The real vfs regenerates on the next Quickshell launch.
- After renames or moves, grep for stale type names (`\bOldName\b`) and stale relative imports (`.js` paths) before committing.
