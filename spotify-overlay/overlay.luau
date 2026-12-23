--!nonstrict
-- Persistent floating now-playing overlay for Spotify, driven by playerctl.

local PLAYER = "spotify"
local SEP = "\31"
local FORMAT = table.concat({
  "{{status}}", "{{title}}", "{{artist}}", "{{album}}",
  "{{mpris:artUrl}}", "{{position}}", "{{mpris:length}}",
}, SEP)

local track = nil -- nil when Spotify isn't running
local polling = false
local artUrl = ""
local artPath = ""
local artPending = ""

local render -- forward declaration

local function split(s, sep)
  local out = {}
  for part in string.gmatch(s .. sep, "(.-)" .. sep) do
    out[#out + 1] = part
  end
  return out
end

local function formatTime(us)
  local seconds = math.max(0, math.floor((tonumber(us) or 0) / 1000000))
  return string.format("%d:%02d", seconds // 60, seconds % 60)
end

local function resolveArt(url)
  if url == artUrl then
    return
  end
  if url == "" then
    artUrl, artPath = "", ""
    return
  end
  if string.sub(url, 1, 7) == "file://" then
    artUrl, artPath = url, noctalia.string.urlDecode(string.sub(url, 8))
    return
  end
  if artPending == url then
    return
  end

  local dataDir = noctalia.pluginDataDir()
  if dataDir == nil then
    return
  end
  local name = string.match(url, "([%w]+)$") or "cover"
  local dest = dataDir .. "/art-" .. name .. ".img"
  if noctalia.fileExists(dest) then
    artUrl, artPath = url, dest
    return
  end

  artPending = url
  noctalia.download(url, dest, function(ok)
    if artPending ~= url then
      return
    end
    artPending = ""
    if not ok then
      return
    end
    -- Keep only the current cover around.
    if artPath ~= "" and artPath ~= dest and string.find(artPath, dataDir, 1, true) == 1 then
      noctalia.removeFile(artPath)
    end
    artUrl, artPath = url, dest
    render()
  end)
end

local function poll()
  if polling then
    return
  end
  polling = noctalia.runAsync({ "playerctl", "-p", PLAYER, "metadata", "--format", FORMAT }, function(result)
    polling = false
    if result.exitCode ~= 0 then
      track = nil
      render()
      return
    end
    local f = split(noctalia.string.trim(result.stdout), SEP)
    track = {
      playing = f[1] == "Playing",
      title = f[2] or "",
      artist = f[3] or "",
      album = f[4] or "",
      positionUs = tonumber(f[6]) or 0,
      lengthUs = tonumber(f[7]) or 0,
    }
    resolveArt(f[5] or "")
    render()
  end, 2000)
end


local function control(...)
  local argv = { "playerctl", "-p", PLAYER, ... }
  noctalia.runAsync(argv, function()
    poll()
  end, 2000)
end

local ART = 60

local function artNode()
  if artPath ~= "" and noctalia.fileExists(artPath) then
    return ui.image({
      key = "art-" .. artPath,
      path = artPath,
      width = ART,
      height = ART,
      radius = 8,
      fit = "cover",
    })
  end
  return ui.column({
    width = ART,
    height = ART,
    radius = 8,
    fill = "surface_container",
    align = "center",
    justify = "center",
  }, {
    ui.glyph({ name = "brand-spotify", size = 24, color = "on_surface_variant" }),
  })
end

local function controlButton(glyph, action, primary)
  return ui.button({
    glyph = glyph,
    variant = primary and "primary" or "ghost",
    width = 24,
    height = 24,
    glyphSize = 12,
    onClick = function() control(action) end,
  })
end

local function renderIdle()
  panel.render(ui.row({ gap = 10, align = "center" }, {
    artNode(),
    ui.column({ flexGrow = 1, gap = 2 }, {
      ui.label({ text = "Spotify isn't running", fontSize = 13, fontWeight = "bold", color = "on_surface" }),
      ui.label({ text = "Start something to see it here", fontSize = 11, color = "on_surface_variant" }),
    }),
  }))
end

local SEGMENTS = 62 -- seek bar is built from flush clickable segments
local SEGMENT_W = 3

local function seekBar(positionSec, lengthSec)
  local filled = 0
  if lengthSec > 0 then
    filled = math.floor(math.clamp(positionSec / lengthSec, 0, 1) * SEGMENTS + 0.5)
  end
  local segments = {}
  for i = 1, SEGMENTS do
    segments[i] = ui.column({
      key = "seg" .. i,
      width = SEGMENT_W,
      height = 12,
      justify = "center",
      onClick = function()
        if lengthSec > 0 then
          local target = math.floor((i - 1) / SEGMENTS * lengthSec)
          track.positionUs = target * 1000000
          render()
          control("position", tostring(target))
        end
      end,
    }, {
      ui.box({
        height = 4,
        fill = i <= filled and "primary" or "surface_container",
      }),
    })
  end
  return ui.row({ gap = 0, align = "center" }, segments)
end

function render()
  if track == nil then
    renderIdle()
    return
  end

  local lengthSec = track.lengthUs / 1000000
  local positionSec = track.positionUs / 1000000
  local subtitle = track.artist ~= "" and track.artist or track.album

  panel.render(ui.row({ gap = 10, align = "center" }, {
    artNode(),
    ui.column({ width = 250, gap = 4, align = "stretch", fill = "#00000000" }, {
      ui.row({ gap = 4, align = "center" }, {
        ui.column({ flexGrow = 1, gap = 1 }, {
          ui.label({
            text = track.title ~= "" and track.title or "Unknown title",
            fontSize = 13,
            fontWeight = "bold",
            color = "on_surface",
            maxLines = 1,
            maxWidth = 165,
          }),
          ui.label({
            text = subtitle,
            fontSize = 11,
            color = "on_surface_variant",
            maxLines = 1,
            maxWidth = 165,
          }),
        }),
        controlButton("player-skip-back-filled", "previous", false),
        controlButton(track.playing and "player-pause-filled" or "player-play-filled", "play-pause", true),
        controlButton("player-skip-forward-filled", "next", false),
      }),
      ui.row({ gap = 6, align = "center" }, {
        ui.label({ text = formatTime(track.positionUs), width = 26, fontSize = 9, color = "on_surface_variant" }),
        seekBar(positionSec, lengthSec),
        ui.label({
          text = formatTime(track.lengthUs),
          width = 26,
          fontSize = 9,
          color = "on_surface_variant",
          textAlign = "end",
        }),
      }),
    }),
  }))
end

-- Second ticks only run while the panel is open, so nothing polls when hidden.
function update()
  poll()
end

function onOpen()
  panel.setWantsSecondTicks(true)
  render()
  poll()
end

function onClose()
  panel.setWantsSecondTicks(false)
end
