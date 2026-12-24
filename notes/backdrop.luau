--!nonstrict
-- Sits behind the notes panel. While the panel is unlocked, it backs it with a nearly
-- solid fill and closes it when you click elsewhere. Locking fades the fill out, so
-- only the background changes and the panel itself stays as it is.

local PANEL_WIDTH = 420 -- as in plugin.toml
local FADE_MS = 180
local DELAY_MS = 350 -- lets the panel finish sliding in first
local OPACITY = 0.9
local offset = tonumber(noctalia.getSetting("shell.panel.floating_offset")) or 8
local radius = 12 * (tonumber(noctalia.getSetting("shell.corner_radius_scale")) or 1)
local clicks = 0
local level = 0
local wait = DELAY_MS

local function dismiss()
  clicks += 1
  noctalia.state.set("notes_dismiss", noctalia.nowMs() .. "-" .. clicks)
end

local function render()
  local here = noctalia.state.get("notes_output") == layer.outputName()
  layer.render(ui.row({ flexGrow = 1, padding = offset, justify = "end", align = "stretch", onClick = dismiss }, {
    ui.box({ width = PANEL_WIDTH, radius = radius, fill = string.format("surface/%.3f", here and level * OPACITY or 0) }),
  }))
end

function onFrameTick(deltaMs)
  if wait > 0 then
    wait -= tonumber(deltaMs) or 16
    return
  end
  local target = noctalia.state.get("notes_locked") == true and 0 or 1
  local step = (tonumber(deltaMs) or 16) / FADE_MS
  level = target == 0 and math.max(0, level - step) or math.min(1, level + step)
  if level == target then
    layer.setNeedsFrameTick(false)
  end
  render()
end

function update()
  noctalia.setUpdateInterval(60000)
  render()
end

layer.setNeedsFrameTick(true)

noctalia.state.watch("notes_locked", function(_value)
  layer.setNeedsFrameTick(true)
end)
