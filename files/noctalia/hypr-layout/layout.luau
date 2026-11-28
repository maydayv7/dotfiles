-- Hyprland Layout Indicator bar widget

local scrollGlyph = noctalia.getConfig("scroll_glyph")
local dwindleGlyph = noctalia.getConfig("dwindle_glyph")
local floatGlyph = noctalia.getConfig("float_glyph")

local layoutCommand = noctalia.getConfig("layout_command")
local floatCommand = noctalia.getConfig("float_command")

local state = {
  layout = "scrolling",
  allFloat = false,
}

local function render()
  if state.allFloat then
    barWidget.setGlyph(floatGlyph)
    barWidget.setTooltip(noctalia.tr("float"))
  elseif state.layout == "dwindle" then
    barWidget.setGlyph(dwindleGlyph)
    barWidget.setTooltip(noctalia.tr("dwindle"))
  else
    barWidget.setGlyph(scrollGlyph)
    barWidget.setTooltip(noctalia.tr("scrolling"))
  end
  barWidget.setText("")
  barWidget.setVisible(true)
end

local layoutRevision = 0
local function refreshLayout()
  layoutRevision = layoutRevision + 1
  local revision = layoutRevision
  if layoutCommand == nil or layoutCommand == "" then
    return
  end
  noctalia.runAsync(layoutCommand, function(result)
    if revision ~= layoutRevision or result.exitCode ~= 0 then
      return
    end
    local out = result.stdout or ""
    if string.find(out, "dwindle", 1, true) then
      state.layout = "dwindle"
    else
      state.layout = "scrolling"
    end
    render()
  end)
end

local floatRevision = 0
local function refreshFloat()
  floatRevision = floatRevision + 1
  local revision = floatRevision
  if floatCommand == nil or floatCommand == "" then
    return
  end
  noctalia.runAsync(floatCommand, function(result)
    if revision ~= floatRevision or result.exitCode ~= 0 then
      return
    end
    local out = result.stdout or ""
    state.allFloat = string.find(out, "true", 1, true) ~= nil
    render()
  end)
end

-- Static otherwise: slow periodic tick down
function update()
  noctalia.setUpdateInterval(60000)
end

local function refreshState()
  refreshLayout()
  refreshFloat()
end

if noctalia.compositor.name() == "hyprland" then
  noctalia.compositor.subscribe({}, function(event, data)
    if event == "reset" then
      state.layout = "scrolling"
      state.allFloat = false
      render()
      refreshState()
    elseif event == "custom" then
      local layout = string.match(data, "^layout:(%S+)$")
      if layout then
        layoutRevision = layoutRevision + 1
        state.layout = layout
        render()
      elseif data == "floatcheck" then
        refreshFloat()
      end
    elseif event == "configreloaded" then
      refreshState()
    elseif event == "workspace" or event == "focusedmon" or event == "activespecial" then
      refreshFloat()
    end
  end)
  refreshState()
end
render()
