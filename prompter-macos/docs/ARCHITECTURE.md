# Architecture and design notes

Prompter is deliberately one Swift file (`src/Prompter.swift`, roughly 500 lines) so it can be built with a single `swiftc` command and read in one sitting.

## Components

| Type | Role |
| --- | --- |
| `PrompterState` | `@MainActor` `ObservableObject` holding the script, settings, scroll offset and the playback timer. It is the single source of truth. |
| `PrompterView` | SwiftUI view for the overlay: a backdrop with the scrolling text drawn in an overlay. |
| `ControlMenuView` | SwiftUI control panel shown in the menu bar popover. |
| `PrompterWindow` | `NSWindow` subclass for the overlay. Can become key and handles its own dragging. |
| `AppDelegate` | Creates the window, status item, popover and script editor, registers global shortcuts and wires callbacks into `PrompterState`. |

```mermaid
flowchart LR
    HK[Carbon global hotkeys] --> S[PrompterState]
    CP[ControlMenuView popover] --> S
    S --> V[PrompterView overlay]
    S -- callbacks --> D[AppDelegate]
    D --> W[PrompterWindow]
    D --> E[Script editor window]
    E -- textDidChange --> S
```

`PrompterState` never touches AppKit windows directly. It calls closures (`onClickThroughChanged`, `onOpenEditor`, `onLoadFile`, `onResetWindow`) that `AppDelegate` supplies, and reads the live window height through `heightProvider`.

## Scroll model

`scrollOffset` is the vertical offset of the text block from the top of the overlay.

- **Start:** `visibleHeight`, so the text begins just below the visible area.
- **Each tick** (every 0.025 s): `scrollOffset -= scrollSpeed`.
- **End:** when `scrollOffset < -(textHeight + 24)` the text has fully left the top. The script then loops back to the start, or stops if looping is off.

`textHeight` is measured with `NSString.boundingRect(with:options:attributes:)` using the same font, with a width of the window width minus 36 points (18 points of padding each side). It is recalculated whenever the script, font size or window size changes. If the current offset is no longer sensible afterwards, it is reset to the start.

## Global shortcuts

Shortcuts use the Carbon `RegisterEventHotKey` API with the Option modifier. This approach does not require Accessibility or Input Monitoring permission. Each hotkey has a numeric identifier (1 to 10) and a shared four-character signature (`PRMT`). The handler runs on the main thread, so it uses `MainActor.assumeIsolated` to reach `PrompterState`. If a registration fails (for example because another app owns the combination), that shortcut is silently skipped.

## Lock and unlock

Locking sets `ignoresMouseEvents = true` and a `.borderless` style mask. Unlocking sets `ignoresMouseEvents = false`, adds `.resizable` and makes the window key. The frame is saved and restored around the style-mask change, because changing the mask can shift it.

## Problems found during development, and why the code looks the way it does

These explain code that might otherwise look odd. Please keep them in mind when refactoring.

1. **The delegate was deallocated immediately.** `NSApplication.delegate` is a weak reference. The delegate is held in a top-level constant (`appDelegate`) so it lives for the lifetime of the process. Without this, nothing appears.
2. **Borderless windows cannot become key by default.** `PrompterWindow` overrides `canBecomeKey` and `canBecomeMain` so unlocked mode can take focus.
3. **`GeometryReader` text measurement went stale.** Loading or editing a script left a wrong height, so the text scrolled away and never returned. Height is now computed directly with `boundingRect`.
4. **`NSHostingView` resized the window to fit its content.** A long script made the text view very tall, which made the window very tall, which broke the restart position and produced a blank overlay. Two fixes keep the layout size independent of the text: `host.sizingOptions = []` and drawing the text in an `.overlay` of a `Color.clear` view.
5. **The overlay could stop redrawing after the text left the screen.** Restart increments `refreshToken`, which is applied with `.id(...)` to the text, forcing SwiftUI to rebuild it. The timer is also recreated.
6. **The window would not drag once unlocked.** `isMovableByWindowBackground` is unreliable over SwiftUI content, so `PrompterWindow.sendEvent` implements dragging itself and leaves an 8-point edge strip for resizing.
7. **The control popover overflowed the screen.** Its contents are now inside a fixed-height `ScrollView` (295 × 400 points), with the most-used controls first. Editing and loading also have global shortcuts as a fallback.

## Known constraints

- Several view-related AppKit calls (`sizingOptions`, `.overlay(alignment:)`) set the practical floor at macOS 13.
- The main-actor isolation relies on Swift 5.9 features (`MainActor.assumeIsolated`).
- The popover and editor use manual AppKit construction rather than SwiftUI scenes, because the app is created without an Xcode project or `@main` entry point.
