local constants = require("constants")

local mainMod = constants.mainMod

local M = {}

local focus = function(direction)
  return hl.dsp.focus({ direction = direction })
end

local move = function(direction)
  return hl.dsp.window.move({ direction = direction })
end

local join = function(direction)
  return hl.dsp.window.move({ into_or_create_group = direction })
end

-- One row per bind. Same key in every layout, different action per layout.
local binds = {
  -- Focus
  { " + h", master = focus("left"), scrolling = hl.dsp.layout("focus l") },
  { " + l", master = focus("right"), scrolling = hl.dsp.layout("focus r") },
  { " + k", master = focus("up"), scrolling = focus("up") },
  { " + j", master = focus("down"), scrolling = focus("down") },

  -- Move window (scrolling: swap columns left/right, move inside column up/down)
  { " + SHIFT + left", master = move("left"), scrolling = hl.dsp.layout("swapcol l") },
  { " + SHIFT + right", master = move("right"), scrolling = hl.dsp.layout("swapcol r") },
  { " + SHIFT + up", master = move("up"), scrolling = move("up") },
  { " + SHIFT + down", master = move("down"), scrolling = move("down") },

  -- Groups (scrolling: left/right move the window between columns)
  { " + CTRL + left", master = join("left"), scrolling = hl.dsp.layout("consume_or_expel prev") },
  { " + CTRL + right", master = join("right"), scrolling = hl.dsp.layout("consume_or_expel next") },
  { " + CTRL + up", master = join("up"), scrolling = join("up") },
  { " + CTRL + down", master = join("down"), scrolling = join("down") },

  -- Former dwindle-only binds
  { " + P", master = hl.dsp.window.pseudo(), scrolling = hl.dsp.layout("fit active") },
  { " + SHIFT + J", master = hl.dsp.layout("togglesplit") },

  -- Column width and centering (scrolling only)
  { " + C", scrolling = hl.dsp.layout("center") },
  { " + R", scrolling = hl.dsp.layout("colresize +conf") },
  { " + equal", scrolling = hl.dsp.layout("colresize +0.1") },
  { " + minus", scrolling = hl.dsp.layout("colresize -0.1") },
  { " + SHIFT + equal", scrolling = hl.dsp.layout("colresize +conf") },
  { " + SHIFT + minus", scrolling = hl.dsp.layout("colresize -conf") },
}

M.setup = function(layout)
  if layout == "scrolling" then
    hl.config({
      scrolling = {
        direction = "right",
        column_width = 0.8,
        focus_fit_method = 1,
        follow_focus = 1,
        wrap_focus = false,
        wrap_swapcol = false,
        fullscreen_on_one_column = true,
        explicit_column_widths = "0.5, 0.8, 1.0",
      },
    })
  end

  for _, row in ipairs(binds) do
    local dsp = row[layout] --[[@as HL.Dispatcher?]]
    if dsp then
      hl.bind(mainMod .. row[1], dsp)
    end
  end
end

return M
