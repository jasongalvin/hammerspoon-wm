-- Menu bar icon with layouts and housekeeping items.

local config = require("config")
local windows = require("windows")

local M = {}

local function buildMenu()
  local items = {}
  for _, layout in ipairs(config.layouts) do
    table.insert(items, {
      title = layout.name,
      fn = function() windows.applyLayout(layout) end,
    })
  end
  table.insert(items, { title = "-" })
  table.insert(items, { title = "Reload config", fn = hs.reload })
  table.insert(items, { title = "Open config folder", fn = function()
    hs.execute("open " .. hs.fs.pathToAbsolute(hs.configdir))
  end })
  table.insert(items, { title = "Hammerspoon console", fn = hs.openConsole })
  table.insert(items, { title = "Hammerspoon preferences", fn = hs.openPreferences })
  return items
end

function M.start()
  M.item = hs.menubar.new(true, "hammerspoon-wm")
  -- Larger glyph than the default menu bar font (~14pt).
  M.item:setTitle(hs.styledtext.new("◧", {
    font = { name = ".AppleSystemUIFont", size = 26 },
    baselineOffset = -2,
  }))
  M.item:setTooltip("Window manager")
  M.item:setMenu(buildMenu)
end

return M
