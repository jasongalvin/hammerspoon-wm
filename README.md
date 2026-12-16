# hammerspoon-wm

Personal keyboard window manager built on [Hammerspoon](https://www.hammerspoon.org/), replacing SizeUp. Shortcuts match SizeUp's defaults.

This is my personal config, shared as-is: feel free to borrow from it, but no support or contributions are expected.

## Shortcuts

| Keys | Action |
|---|---|
| ⌃⌥⌘ ← / → / ↑ / ↓ | Left / right / top / bottom half |
| ⌃⌥⌘ M | Maximize |
| ⌃⌥⌘ C | Center: 3/4 width, full height |
| ⌃⌥⇧ ← / ↑ / ↓ / → | Upper-left / upper-right / lower-left / lower-right quarter |
| ⌃⌥ → / ← | Move window to next / previous monitor |
| ⌃⌥⌘ / | Snap back (undo last move) |
| ⌃⌥⌘ L | Layout: Terminal left, Chrome right |
| ⌥ Tab / ⌥⇧ Tab | Switch between individual windows on this desktop |

Layouts are also in the ◧ menu bar icon.

## Bing daily wallpaper (optional)

Off by default. Turn it on or off with **Bing daily wallpaper** in the ◧ menu; the choice is remembered. **Next photo** steps back through Bing's recent photos; the next new daily photo replaces whichever one you picked. It needs no account. Photos are saved in `~/Pictures/Bing Daily` (the newest 30 are kept), and the settings are in `config.lua`.

macOS sets wallpaper per Space, so other Spaces update when you switch to them. Turning it off puts back the previous image on the current Space only. If you used a dynamic or aerial wallpaper, pick it again in System Settings.

Concept from the [BingDaily Spoon](https://github.com/Hammerspoon/Spoons/tree/master/Source/BingDaily.spoon) by [ashfinal](https://github.com/ashfinal); the code here is a separate implementation.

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
- `wallpaper.lua`: optional Bing daily wallpaper
- `menubar.lua`: menu bar icon
- `init.lua`: entry point; auto-reloads when any `.lua` file changes

## Not ported from SizeUp

- Move window to adjacent Space (⌃⌘ arrows): macOS no longer lets tools move windows between Spaces reliably.

## License

MIT. See [LICENSE](LICENSE).
