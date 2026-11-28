-- Hyprland Submap Indicator bar widget

local glyph = noctalia.getConfig("glyph")
local showGlyph = noctalia.getConfig("show_glyph")
local aliasList = noctalia.getConfig("aliases")
local hyprctl = noctalia.getConfig("hyprctl_path")

-- Aliases
local aliases = {}
if type(aliasList) == "table" then
  for _, entry in ipairs(aliasList) do
    local key, label = string.match(entry, "^([^=]+)=(.*)$")
    if key ~= nil then
      aliases[key] = label
    end
  end
end

local function apply(name)
  if name == nil or name == "" or name == "default" then
    barWidget.setText("")
    barWidget.setTooltip("")
    barWidget.setVisible(false)
    return
  end

  local display = aliases[name] or name

  if showGlyph then
    barWidget.setGlyph(glyph)
  end
  barWidget.setText(display)
  barWidget.setTooltip(noctalia.tr("active") .. display)
  barWidget.setVisible(true)
end

-- Static otherwise: slow periodic tick down
function update()
  noctalia.setUpdateInterval(60000)
end

apply("")

if noctalia.compositor.name() == "hyprland" then
  local revision = 0
  local function refresh()
    revision = revision + 1
    local queryRevision = revision
    noctalia.runAsync({ hyprctl, "submap" }, function(result)
      if queryRevision == revision and result.exitCode == 0 then
        apply(string.match(result.stdout, "^([^\r\n]*)"))
      end
    end)
  end

  noctalia.compositor.subscribe({}, function(event, data)
    if event == "submap" then
      revision = revision + 1
      apply(data)
    elseif event == "reset" then
      apply("")
      refresh()
    end
  end)
  refresh()
end
