# Repository Guidelines

## Project Structure & Module Organization

This workspace contains four related projects. Run commands from the relevant component directory.

- `macsteam-main/`: C dylib code in `src/`, dependencies in `vendor/`, signature assets in `signatures/`, and the configuration app in `macsteam-app/`.
- `macsteam-ui/`: Swift package with code in `Sources/`; `.build/` contains generated output.
- `NotProton-main/`: compatibility tooling in `dylib/`, `bridge/`, `steam-shim/`, `plugin-host/`, and `fonts/`. Checks live in `dylib/tests/` and `plugin-host/tests/`.
- `MacGameFix-main/`: application in `app/`, engine code and tests in `engine/`, game fixes in `fixes/`, and documentation in `docs/`.

## Build, Test, and Development Commands

- `cd macsteam-main && make rebuild`: clean and rebuild the dylib.
- `cd macsteam-main/macsteam-app && bash make_app.sh`: build the configuration app.
- `cd macsteam-ui && swift build`: compile the Swift package.
- `cd NotProton-main && make`: build the default target.
- `cd NotProton-main && make plugin-host-tests`: run plugin host checks.

Native builds require macOS and Apple development tools. The C Makefiles target Apple silicon and macOS 15. Review component prerequisites before building additional tooling.

## Coding Style & Naming Conventions

Follow surrounding code: C sources use four-space indentation, same-line opening braces, and snake_case functions. Preserve component prefixes such as `sx_`. Use tabs for Makefile recipes. Follow existing Swift naming and formatting within each target. Keep vendored code changes separate. No workspace-wide formatter is established.

## Testing Guidelines

Run checks belonging to the changed component. Existing checks include shell scripts, Python scripts, and compiled helpers. Preserve descriptive names such as `*check.sh`. Read scripts before execution to understand dependencies and filesystem effects. No workspace-wide coverage threshold is established. For UI changes, record manual verification and include screenshots.

## Commit & Pull Request Guidelines

The workspace root has no Git history available to establish commit conventions. Use concise, imperative subjects identifying the affected component. Pull requests should explain the problem, resulting behavior, relevant issues, and validation commands with results. State required macOS, Steam, or compatibility-tool versions when relevant.
