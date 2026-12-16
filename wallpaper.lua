-- Optional: Bing's daily photo as the wallpaper. No account or API key needed.
-- Turned on and off from the menu bar icon; the choice survives restarts.
-- Concept from the BingDaily Spoon by ashfinal (github.com/Hammerspoon/Spoons).

local config = require("config").wallpaper

-- Load these now rather than on first use inside a callback.
local _ = { hs.http, hs.image, hs.json, hs.task }

local M = {}

local FEED = "https://www.bing.com/HPImageArchive.aspx?format=js&idx=0&n=8"
local KEY = "hammerspoon-wm.wallpaper." -- prefix for saved settings

local watchers = {}
local task, retryTimer, wakeTimer
local session = 0 -- goes up on every start/stop, so late replies are ignored
local busy = false

local function get(name) return hs.settings.get(KEY .. name) end
local function set(name, value) hs.settings.set(KEY .. name, value) end

local function fileURL(path)
  return "file://" .. path:gsub("[^%w/._~-]", function(c)
    return string.format("%%%02X", c:byte())
  end)
end

local function isOurs(url)
  return url ~= nil and url:find(fileURL(config.folder .. "/"), 1, true) == 1
end

function M.isEnabled()
  local saved = get("enabled")
  if saved == nil then return config.enabled end
  return saved
end

function M.caption()
  return get("caption")
end

-- Set the downloaded photo on every screen (macOS applies it to the Space
-- each screen is showing), remembering what was there before.
local function apply()
  local path = get("path")
  if not M.isEnabled() or not path or not hs.fs.attributes(path) then return end
  local url = fileURL(path)
  local originals = get("originals") or {}
  for _, screen in ipairs(hs.screen.allScreens()) do
    local current = screen:desktopImageURL()
    if current ~= url then
      if current and not isOurs(current) then
        originals[screen:getUUID()] = current
      end
      screen:desktopImageURL(url)
    end
  end
  set("originals", originals)
end

local function restore()
  local originals = get("originals") or {}
  for _, screen in ipairs(hs.screen.allScreens()) do
    local original = originals[screen:getUUID()]
    if original and isOurs(screen:desktopImageURL()) then
      screen:desktopImageURL(original)
    end
  end
end

-- Delete all but the newest photos, never the one in use. Only touches files
-- named YYYYMMDD.jpg.
local function prune()
  local names = {}
  for name in hs.fs.dir(config.folder) do
    if name:match("^%d%d%d%d%d%d%d%d%.jpg$") then table.insert(names, name) end
  end
  table.sort(names, function(a, b) return a > b end)
  for i = config.keep + 1, #names do
    local path = config.folder .. "/" .. names[i]
    if path ~= get("path") then os.remove(path) end
  end
end

-- Get Bing's recent photos, newest first: done(photos) or done(nil, err).
local function fetchPhotos(done)
  local mySession = session
  hs.http.asyncGet(FEED, nil, function(status, body)
    if mySession ~= session then return end
    if status ~= 200 then return done(nil, "feed returned status " .. tostring(status)) end

    local ok, data = pcall(hs.json.decode, body)
    local images = ok and type(data) == "table" and data.images
    local photos = {}
    for _, image in ipairs(type(images) == "table" and images or {}) do
      local date, base = image.startdate, image.urlbase
      -- The reply decides what we download, so accept only the expected shapes.
      if type(date) == "string" and date:match("^%d%d%d%d%d%d%d%d$")
        and type(base) == "string" and base:match("^/th%?id=OHR%.[%w_-]+$") then
        table.insert(photos, {
          date = date,
          url = "https://www.bing.com" .. base .. "_UHD.jpg",
          caption = type(image.copyright) == "string" and image.copyright or nil,
        })
      end
    end
    if #photos == 0 then return done(nil, "unexpected reply from the feed") end
    done(photos)
  end)
end

-- Download a photo unless we already have it, then make it the wallpaper.
-- Calls done() or done(err).
local function show(photo, done)
  local mySession = session
  local path = config.folder .. "/" .. photo.date .. ".jpg"

  local function use()
    set("path", path)
    set("date", photo.date)
    set("caption", photo.caption)
    apply()
    prune()
    done()
  end

  if hs.fs.attributes(path) then return use() end

  hs.fs.mkdir(config.folder)
  local partial = path .. ".part"
  task = hs.task.new("/usr/bin/curl", function(exitCode, _, stdErr)
    if mySession ~= session then
      os.remove(partial)
      return
    end
    task = nil
    if exitCode ~= 0 then
      os.remove(partial)
      return done("download failed: " .. tostring(stdErr))
    end
    if not hs.image.imageFromPath(partial) then
      os.remove(partial)
      return done("download was not an image")
    end
    local renamed, err = os.rename(partial, path)
    if not renamed then return done("could not save photo: " .. tostring(err)) end
    use()
  end, {
    "-sSf", "--proto", "=https", "--max-time", "120", "-o", partial, photo.url,
  })
  if not task or not task:start() then done("could not start curl") end
end

-- Automatic check: switch to the newest photo when Bing has published one we
-- haven't shown yet. Otherwise leave the current choice alone.
function M.refresh()
  if not M.isEnabled() or busy then return end
  busy = true

  local function finish(err)
    busy = false
    if err then
      print("Wallpaper: " .. err .. "; retrying in 10 minutes")
      if retryTimer then retryTimer:stop() end
      retryTimer = hs.timer.doAfter(600, M.refresh)
    end
  end

  fetchPhotos(function(photos, err)
    if not photos then return finish(err) end
    local newest = photos[1]
    local path = get("path")
    if get("latest") == newest.date and path and hs.fs.attributes(path) then
      apply()
      return finish()
    end
    show(newest, function(showErr)
      if not showErr then set("latest", newest.date) end
      finish(showErr)
    end)
  end)
end

-- Menu item: step back one photo, returning to the newest after the oldest.
function M.next()
  if not M.isEnabled() then return end
  if busy then
    hs.alert.show("Still loading a photo")
    return
  end
  busy = true

  local function finish(err)
    busy = false
    if err then
      print("Wallpaper: " .. err)
      hs.alert.show("Could not load the next photo")
    end
  end

  fetchPhotos(function(photos, err)
    if not photos then return finish(err) end
    local index = 0
    for i, photo in ipairs(photos) do
      if photo.date == get("date") then index = i end
    end
    show(photos[index % #photos + 1], finish)
  end)
end

local function stop()
  session = session + 1
  busy = false
  if task then task:terminate() end
  if retryTimer then retryTimer:stop() end
  if wakeTimer then wakeTimer:stop() end
  task, retryTimer, wakeTimer = nil, nil, nil
  for _, w in pairs(watchers) do w:stop() end
  watchers = {}
end

-- Called at launch, and again when the feature is turned on.
function M.start()
  stop()
  if not M.isEnabled() then return end
  watchers.timer = hs.timer.doEvery(config.checkEveryHours * 3600, M.refresh)
  watchers.screens = hs.screen.watcher.new(apply):start()
  watchers.spaces = hs.spaces.watcher.new(apply):start()
  watchers.wake = hs.caffeinate.watcher.new(function(event)
    if event == hs.caffeinate.watcher.systemDidWake then
      -- Give the network a moment to come back.
      wakeTimer = hs.timer.doAfter(15, M.refresh)
    end
  end):start()
  apply()
  M.refresh()
end

function M.setEnabled(on)
  set("enabled", on)
  if on then
    M.start()
  else
    stop()
    restore()
  end
end

return M
