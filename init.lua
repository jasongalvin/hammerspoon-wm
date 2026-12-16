-- Entry point. Hammerspoon loads this from ~/.hammerspoon (a symlink to this repo).

require("hs.ipc")    -- enables the `hs` command-line tool
hs.autoLaunch(true)  -- start at login
hs.menuIcon(false)   -- hide Hammerspoon's own icon; ours has its menu items

require("windows").start()
require("menubar").start()
require("wallpaper").start() -- does nothing unless turned on

-- Reload automatically when a .lua file in the repo changes.
local realDir = hs.fs.pathToAbsolute(hs.configdir)
ConfigWatcher = hs.pathwatcher.new(realDir, function(paths)
  for _, p in ipairs(paths) do
    if p:sub(-4) == ".lua" then
      hs.reload()
      return
    end
  end
end):start()

hs.alert.show("Window manager loaded")
