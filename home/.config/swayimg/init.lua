swayimg.text.size = 18
swayimg.viewer.default_scale = "fill"

-- Load all images from the folder of the opened file
swayimg.imagelist.adjacent = true

local NEXT_KEYS = { "Right", "l", "n" }
local PREV_KEYS = { "Left", "h", "p" }
local GALLERY_UP_KEYS = { "Up", "k" }
local GALLERY_DOWN_KEYS = { "Down", "j" }

local all_modes = { swayimg.viewer, swayimg.gallery, swayimg.slideshow }
local stepping_modes = { swayimg.viewer, swayimg.slideshow }

local function quote(s)
  return "'" .. (s:gsub("'", "'\\''")) .. "'"
end

local function trash(mode)
  local image = mode.get_image()
  if not image then
    return
  end

  local ok = os.execute("gio trash -- " .. quote(image.path))
  if ok == true or ok == 0 then
    swayimg.imagelist.remove(image.path)
  else
    swayimg.text.status = "Trash failed: " .. image.path
  end
end

local function marked_paths()
  local paths = {}
  for _, entry in ipairs(swayimg.imagelist.get()) do
    if entry.mark then
      table.insert(paths, entry.path)
    end
  end
  return paths
end

local function copy_marked_to_clipboard()
  local pipe = io.popen("wl-copy", "w")
  if not pipe then
    return
  end
  for _, path in ipairs(marked_paths()) do
    pipe:write(path, "\n")
  end
  pipe:close()
end

local function copy_current_to_clipboard(mode)
  local image = mode.get_image()
  if not image then
    return
  end
  local pipe = io.popen("wl-copy", "w")
  if not pipe then
    return
  end
  local ok = pipe:write(image.path)
  local closed, code = pipe:close()
  if ok and (closed == true or closed == 0) then
    swayimg.text.status = "Copied path: " .. image.path
  else
    swayimg.text.status = "Copy failed (" .. tostring(code) .. "): " .. image.path
  end
end

for _, mode in ipairs(all_modes) do
  mode.on_key("q", function()
    swayimg.exit()
  end)
  mode.on_key("Delete", function()
    trash(mode)
  end)
  mode.on_key("Ctrl-c", function()
    copy_current_to_clipboard(mode)
  end)
end

for _, mode in ipairs(stepping_modes) do
  mode.on_key(NEXT_KEYS, function()
    mode.open("next")
  end)
  mode.on_key(PREV_KEYS, function()
    mode.open("prev")
  end)
end

swayimg.gallery.on_key(NEXT_KEYS, function()
  swayimg.gallery.select("right")
end)
swayimg.gallery.on_key(PREV_KEYS, function()
  swayimg.gallery.select("left")
end)
swayimg.gallery.on_key(GALLERY_UP_KEYS, function()
  swayimg.gallery.select("up")
end)
swayimg.gallery.on_key(GALLERY_DOWN_KEYS, function()
  swayimg.gallery.select("down")
end)

-- swayimg.viewer.on_image_change(function()
--   local image = swayimg.viewer.get_image()
--   if image then
--     swayimg.set_window_size(image.width, image.height)
--   end
-- end)

swayimg.gallery.on_image_change(function()
  local image = swayimg.gallery.get_image()
  if image then
    swayimg.title = "Gallery: " .. image.path
  end
end)

swayimg.gallery.on_key("Ctrl-p", copy_marked_to_clipboard)
