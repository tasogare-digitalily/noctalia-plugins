local function toggleSpecial(name)
  noctalia.runAsync({ "hyprctl", "dispatch", "hl.dsp.workspace.toggle_special(\"" .. name .. "\")" })
end

local function render()
  panel.render(ui.column({ gap = 8, padding = 12 }, {
    ui.button({ text = "Spotify", glyph = "brand-spotify", onClick = "onSpotify" }),
    ui.button({ text = "Discord", glyph = "brand-discord", onClick = "onDiscord" }),
    ui.button({ text = "Steam", glyph = "brand-steam", onClick = "onSteam" }),
    ui.button({ text = "Mail", glyph = "mail", onClick = "onMail" }),
  }))
end

function onOpen(context)
  render()
end

function onSpotify()
  toggleSpecial("spotify")
end

function onDiscord()
  toggleSpecial("discord")
end

function onSteam()
  toggleSpecial("steam")
end

function onMail()
  toggleSpecial("mail")
end
