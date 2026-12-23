--!nonstrict
-- Bar widget that opens the notes panel.

local glyph = noctalia.getConfig("glyph")

local function render()
  barWidget.setGlyph(glyph)
  barWidget.setTooltip(noctalia.tr("title"))
end

function update()
  render()
end

function onClick()
  local locked = noctalia.state.get("notes_open") == "locked"
  noctalia.togglePanel(locked and "digitalily/notes:locked" or "digitalily/notes:panel")
end

render()
