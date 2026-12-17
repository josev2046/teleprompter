# Usage guide

## Starting and quitting

Run `./build/Prompter` from Terminal, or open `build/Prompter.app` if you built the bundle with `./build.sh --app`. Prompter has no Dock icon; look for the captions icon in the menu bar.

To quit, open the control panel and click **Quit**, or press Ctrl+C in the Terminal window running it.

## The overlay

The overlay opens at the top centre of the main display, 460 × 95 points, about 12 points below the top of the usable screen area. Text scrolls upwards from just below the bottom edge of the overlay.

### Locked mode (default)

The overlay ignores all mouse input, so clicks pass through to whatever is underneath. It has a faint white outline and a rounded corner.

### Unlocked mode

Press **Option+L** or untick the lock toggle in the control panel. The overlay then shows a yellow border, a stronger backdrop (at least 75% opacity) and accepts mouse input:

- **Move:** click and drag anywhere inside the overlay, except within 8 points of an edge.
- **Resize:** drag from within 8 points of an edge or corner. The minimum size is 220 × 55 points.

Press **Option+L** again to lock it.

### Lost or oversized overlay

Press **Option+0**, or click **Reset Window Size/Position** in the control panel. This restores the default size and position and restarts the script.

## Scripts

### Editing

Choose **Edit Script...** (or press **Option+E**). The editor is a plain-text window. Changes appear in the overlay as you type, but the scroll position is not reset; press **Option+R** to restart from the top.

### Loading a file

Choose **Load .txt...** (or press **Option+O**) and pick a plain-text file.

- Files must be UTF-8.
- Windows line endings (`\r\n`) are converted to `\n`.
- Loading replaces the current script, updates the editor and restarts from the top.

## Playback

| Control | Effect |
| --- | --- |
| Play / Pause | Starts or stops scrolling |
| Restart | Recalculates the text height, returns to the start and rebuilds the text view |
| Scroll Up / Down | Nudges the text by 40 points |
| Loop when finished | When on, the script returns to the start at the end. When off, playback stops. |

Scrolling runs at 40 updates per second and moves the text by *speed* points per update, so the default speed of 0.7 is roughly 28 points per second.

## Appearance

- **Font size:** 15 to 36 pt, in a semibold rounded system font.
- **Backdrop opacity:** 15% to 85% in locked mode. Unlocked mode never drops below 75% so the overlay stays visible.

## Tips

- Place the overlay directly beneath or beside your webcam, and keep the font large enough to read at arm's length without leaning in.
- Rehearse once with the speed set to your natural reading pace, then use Option+Up / Down for small corrections while recording.
- Insert blank lines in the script to create pauses.
