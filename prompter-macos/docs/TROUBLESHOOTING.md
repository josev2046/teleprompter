# Troubleshooting

## Nothing appears when I run it

- Check Terminal for a compile error. If there is one, open an issue and include the full text and the output of `sw_vers` and `swift --version`.
- Look at the menu bar. On a crowded menu bar the icon can be hidden behind the notch or an overflow menu.
- Make sure macOS 13 or later is installed.

## The overlay is blank, tiny, huge or has moved off screen

Press **Option+0**, or use **Reset Window Size/Position** in the control panel. This restores the default 460 × 95 frame at the top centre of the main display.

## The text has scrolled past the end and will not return

Press **Option+R** or click **Restart**. If looping is off, playback stops at the end by design; restart to play again.

## I cannot drag or resize the overlay

- The overlay must be **unlocked** (yellow border). Press Option+L or untick the lock toggle.
- Dragging works anywhere except within 8 points of the edge. Resizing works from within 8 points of the edge or a corner.

## The control panel is cut off

The panel is a fixed 295 × 400 points and scrolls. If it is still clipped on a small or heavily scaled display, scroll inside it, or use the shortcuts Option+E (edit) and Option+O (open file).

## A shortcut does nothing

Another app is probably using the same combination, and registration of that shortcut failed silently. Quit the other app, or edit the `bindings` array in `registerCarbonHotkeys()` to use different keys (for example add `controlKey`: `UInt32(optionKey | controlKey)`), and rebuild.

## I cannot type certain characters while Prompter is running

Global Option shortcuts consume the keystroke before the active app sees it. While Prompter runs you cannot type the characters produced by Option+Space, L, R, 0, E, O or the arrow keys, and Option+Left / Right will not jump by word. Quit Prompter, or change the modifier as above.

## The overlay appears in my screen share or recording

Hiding relies on `sharingType = .none`, which some capture methods ignore. Check how your conferencing or recording software captures the screen, and consider sharing a single window or application rather than the whole display.

## Loading a text file does nothing

The file must be UTF-8 plain text. Re-save it as UTF-8 from a text editor. Other encodings fail to load without an error message.

## Closing Terminal quits Prompter

Running `./build/Prompter` ties it to that Terminal session. Build the app bundle (`./build.sh --app`) and open it with `open build/Prompter.app` to run it independently.

## macOS refuses to open the app bundle

Locally built apps carry only an ad-hoc signature. If Gatekeeper complains, right-click the app, choose **Open**, and confirm. Distributing the app to others would need a Developer ID signature and notarisation.

## I cannot find the Quit button

From version 0.2.0 it is pinned at the bottom right of the control panel. If you cannot see it, you are running an older build: quit the old copy (Ctrl+C in its Terminal window, or `pkill Prompter`), rebuild with `./build.sh` and run it again. The panel footer shows the version number.

## My options differ after restarting

- Check the version in the panel footer. Old builds do not save settings.
- The command-line binary and the `.app` bundle store settings separately, so switching between them looks like lost settings.
- Two copies may be running. Only one can own the global shortcuts; run `pkill Prompter` and start again.
- To clear saved settings: `defaults delete Prompter` (binary) or `defaults delete com.example.prompter` (app bundle).

## My Dock icon still launches the old version

The Dock shortcut points at a specific `Prompter.app`. Rebuilding with `./build.sh --app` replaces the bundle at that path, so the shortcut will pick up the new build after you run `pkill Prompter` and relaunch. If the app was built somewhere else (for example a different folder), either rebuild there or drag the new `Prompter.app` onto the Dock and remove the old icon. Confirm the version in the footer of the control panel.
