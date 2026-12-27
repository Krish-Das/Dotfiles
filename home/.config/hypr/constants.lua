local defaults = {
  layout = "scrolling", -- "scrolling" or "master"
  mainMod = "SUPER",
  terminal = "footclient -N || foot",
  fileManager = "nautilus",
  menu = "fuzzel",
}

-- Per-machine values: ~/.config/hypr/constants_local.lua (not tracked by git).
-- That file must only return a table. It must not call hl.*.
local ok, overrides = pcall(require, "constants_local")
if not ok or type(overrides) ~= "table" then
  overrides = {}
end

local constants = {}
for key, value in pairs(defaults) do
  if overrides[key] ~= nil then
    constants[key] = overrides[key]
  else
    constants[key] = value
  end
end

return constants
