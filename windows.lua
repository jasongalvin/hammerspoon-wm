-- Window actions: snapping, monitor moves, snap back, layouts, switcher.

local config = require("config")

local M = {}

hs.window.animationDuration = 0

-- Previous frame per window id, for snap back.
local history = {}

local function remember(win)
  history[win:id()] = win:frame()
end

local function withFocused(fn)
  return function()
    local win = hs.window.focusedWindow()
    if not win then
      hs.alert.show("No focused window")
      return
    end
    fn(win)
  end
end

function M.moveToUnit(win, unit)
  remember(win)
  win:moveToUnit(unit)
end

function M.snapBack(win)
  local frame = history[win:id()]
  if not frame then
    hs.alert.show("Nothing to snap back to")
    return
  end
  remember(win) -- so pressing it again toggles back
  win:setFrame(frame)
end

-- True if the window (nearly) fills its screen. Some apps, like Terminal,
-- size in character steps, so allow a small gap.
local function isMaximized(win)
  local f, s = win:frame(), win:screen():frame()
  local slack = 40
  return f.w >= s.w - slack and f.h >= s.h - slack
end

function M.center(win)
  remember(win)
  if isMaximized(win) then
    -- Centering a full-screen-size window does nothing, so shrink it to a
    -- centered column: 3/4 of the width, full height.
    win:moveToUnit({ 0.125, 0, 0.75, 1 })
  else
    win:centerOnScreen(nil, true) -- keep size, stay fully on screen
  end
end

function M.toScreen(win, which)
  local screen = win:screen()
  local target = (which == "next") and screen:next() or screen:previous()
  if target == screen then return end
  remember(win)
  win:moveToScreen(target, false, true)
end

-- Most recently used standard window of an app, or nil.
local function recentWindow(appName)
  local app = hs.application.get(appName)
  if not app then return nil end
  local win = app:mainWindow()
  if win and win:isStandard() and not win:isMinimized() then return win end
  for _, w in ipairs(app:allWindows()) do
    if w:isStandard() and not w:isMinimized() then return w end
  end
  return nil
end

function M.applyLayout(layout)
  local focused = hs.window.focusedWindow()
  local screen = focused and focused:screen() or hs.screen.mainScreen()
  local missing = {}
  for _, spec in ipairs(layout.windows) do
    local win = recentWindow(spec.app)
    if win then
      remember(win)
      if win:screen() ~= screen then win:moveToScreen(screen) end
      win:moveToUnit(spec.unit)
      win:focus() -- raises just this window, not the whole app
    else
      table.insert(missing, spec.app)
    end
  end
  if #missing > 0 then
    hs.alert.show("No window for: " .. table.concat(missing, ", "))
  end
end

local function bind(spec, fn)
  local mods = config.mods[spec.mods] or spec.mods
  local hk = hs.hotkey.bind(mods, spec.key, fn)
  if not hk then
    print("Could not bind " .. table.concat(mods, "+") .. "+" .. spec.key ..
          " (is another app, e.g. SizeUp, using it?)")
  end
end

function M.start()
  for _, action in ipairs(config.actions) do
    bind(action, withFocused(function(win) M.moveToUnit(win, action.unit) end))
  end

  bind(config.center,      withFocused(M.center))
  bind(config.snapBack,    withFocused(M.snapBack))
  bind(config.nextMonitor, withFocused(function(win) M.toScreen(win, "next") end))
  bind(config.prevMonitor, withFocused(function(win) M.toScreen(win, "prev") end))

  for _, layout in ipairs(config.layouts) do
    if layout.key then
      bind(layout, function() M.applyLayout(layout) end)
    end
  end

  -- Per-window switcher: ⌥Tab / ⌥⇧Tab. Unlike ⌘Tab, it brings forward only
  -- the chosen window, not every window of that app.
  M.switcher = hs.window.switcher.new(
    hs.window.filter.new():setCurrentSpace(true):setDefaultFilter({}),
    { showThumbnails = false, showSelectedThumbnail = false }
  )
  hs.hotkey.bind(config.mods.switcher, "tab",
    function() M.switcher:next() end)
  hs.hotkey.bind(hs.fnutils.concat({ "shift" }, config.mods.switcher), "tab",
    function() M.switcher:previous() end)
end

return M
