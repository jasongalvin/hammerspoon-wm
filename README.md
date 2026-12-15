# hammerspoon-wm

Personal keyboard window manager built on [Hammerspoon](https://www.hammerspoon.org/), replacing SizeUp. Shortcuts match SizeUp's defaults.

This is my personal config, shared as-is: feel free to borrow from it, but no support or contributions are expected.

## Shortcuts

| Keys | Action |
|---|---|
| ⌃⌥⌘ ← / → / ↑ / ↓ | Left / right / top / bottom half |
| ⌃⌥⌘ M | Maximize |
| ⌃⌥⌘ C | Center (keeps size; a maximized window becomes a centered 3/4-width column) |
| ⌃⌥⇧ ← / ↑ / ↓ / → | Upper-left / upper-right / lower-left / lower-right quarter |
| ⌃⌥ → / ← | Move window to next / previous monitor |
| ⌃⌥⌘ / | Snap back (undo last move) |
| ⌃⌥⌘ L | Layout: Terminal left, Chrome right |
| ⌥ Tab / ⌥⇧ Tab | Switch between individual windows on this desktop |

Layouts are also in the ◧ menu bar icon.

## Setup

```sh
brew install --cask hammerspoon
ln -s ~/Sites/hammerspoon-wm ~/.hammerspoon
open -a Hammerspoon
```

Grant Hammerspoon **Accessibility** access in System Settings ▸ Privacy & Security.

## Files

- `config.lua`: shortcuts and layouts (edit this)
- `windows.lua`: window actions and the window switcher
- `menubar.lua`: menu bar icon
- `init.lua`: entry point; auto-reloads when any `.lua` file changes

## Not ported from SizeUp

- Move window to adjacent Space (⌃⌘ arrows): macOS no longer lets tools move windows between Spaces reliably.

## License

MIT. See [LICENSE](LICENSE).
