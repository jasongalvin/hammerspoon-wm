-- User settings: shortcuts and layouts.
-- Edit this file to change behaviour; the other modules read from it.

local M = {}

-- Modifier sets, matching SizeUp's defaults.
M.mods = {
  halves   = { "ctrl", "alt", "cmd" },   -- ⌃⌥⌘
  quarters = { "ctrl", "alt", "shift" }, -- ⌃⌥⇧
  monitor  = { "ctrl", "alt" },          -- ⌃⌥
  switcher = { "alt" },                  -- ⌥ (Tab / ⇧Tab)
}

-- Window positions as fractions of the screen: x, y, w, h.
M.actions = {
  { name = "Left half",    mods = "halves",   key = "left",  unit = { 0,   0,   0.5, 1   } },
  { name = "Right half",   mods = "halves",   key = "right", unit = { 0.5, 0,   0.5, 1   } },
  { name = "Top half",     mods = "halves",   key = "up",    unit = { 0,   0,   1,   0.5 } },
  { name = "Bottom half",  mods = "halves",   key = "down",  unit = { 0,   0.5, 1,   0.5 } },
  { name = "Maximize",     mods = "halves",   key = "m",     unit = { 0,   0,   1,   1   } },
  { name = "Upper left",   mods = "quarters", key = "left",  unit = { 0,   0,   0.5, 0.5 } },
  { name = "Upper right",  mods = "quarters", key = "up",    unit = { 0.5, 0,   0.5, 0.5 } },
  { name = "Lower left",   mods = "quarters", key = "down",  unit = { 0,   0.5, 0.5, 0.5 } },
  { name = "Lower right",  mods = "quarters", key = "right", unit = { 0.5, 0.5, 0.5, 0.5 } },
}

M.center      = { mods = "halves",  key = "c" }      -- centered column, 3/4 width, full height
M.snapBack    = { mods = "halves",  key = "/" }      -- undo last move (SizeUp "Snap Back")
M.nextMonitor = { mods = "monitor", key = "right" }
M.prevMonitor = { mods = "monitor", key = "left" }

-- Named layouts: each puts the most recently used window of an app in a
-- spot on the screen of the currently focused window. Listed in the menu bar.
M.layouts = {
  {
    name = "Terminal left / Chrome right",
    mods = "halves", key = "l",
    windows = {
      { app = "Google Chrome", unit = { 0.5, 0, 0.5, 1 } },
      { app = "Terminal",      unit = { 0,   0, 0.5, 1 } }, -- last = gets focus
    },
  },
}

-- Bing's daily photo as wallpaper. `enabled` is only the starting value: once
-- you use the on/off item in the menu bar, that choice is remembered instead.
M.wallpaper = {
  enabled = false,
  folder = os.getenv("HOME") .. "/Pictures/Bing Daily",
  keep = 30,           -- number of photos to keep
  checkEveryHours = 3,
}

return M
