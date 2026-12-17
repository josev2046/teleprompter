# Changelog

All notable changes are recorded here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses [Semantic Versioning](https://semver.org/).

## [0.2.0] - 2026-12-17

### Added

- The script, scroll speed, font size, backdrop opacity and loop setting are saved and restored on launch.
- Version label in the control panel, so you can tell which build is running.

### Changed

- Tidied the indentation of the control panel code.

### Fixed

- The Quit button was at the bottom of the scrolling control panel and easy to miss. It is now pinned below the scrolling area and always visible.

## [0.1.0] - 2026-12-17

First documented release.

### Added

- Floating, click-through teleprompter overlay with menu bar control panel.
- Unlock mode with custom dragging and edge resizing.
- Global Option-key shortcuts: play/pause, restart, lock/unlock, speed, nudge, reset window, edit script, open file.
- Script editor window and `.txt` file loading.
- Adjustable speed, font size and backdrop opacity, plus a loop toggle.
- Reset Window Size/Position control.
- `build.sh` with an optional `--app` bundle build.

### Fixed during development

- App showed nothing because its delegate was deallocated (now held strongly).
- Unlocked mode could not take focus (borderless window now allows key status).
- Overlay went blank after loading or editing a script (text height is now measured directly, and the hosting view no longer resizes the window).
- Text could not be restarted after scrolling off the end (full restart rebuilds the view and timer; added a loop toggle and Option+R).
- Overlay could not be moved once unlocked (manual drag handling).
- Control panel overflowed the screen, hiding Edit and Load (now scrollable, with shortcuts as a fallback).
