local runtime = os.getenv("XDG_RUNTIME_DIR") .. "/hypr/" .. os.getenv("HYPRLAND_INSTANCE_SIGNATURE")
local tag = "workspace-floated"

-- Keep the mode for empty workspaces and across config reloads
local function modeFile(ws)
  local key = ws.id > 0 and tostring(ws.id) or ws.name
  key = key:gsub("([^%w._~-])", function(c)
    return string.format("%%%02X", c:byte())
  end)
  return runtime .. "/float-workspace-" .. key
end

local function isEnabled(ws)
  local file = io.open(modeFile(ws), "r")
  if not file then
    return false
  end
  file:close()
  return true
end

local function applyMode(window, ws)
  if not ws then
    return
  end
  if isEnabled(ws) then
    if not window.floating then
      hl.dispatch(hl.dsp.window.float({ window = window, action = "set" }))
      hl.dispatch(hl.dsp.window.tag({ window = window, tag = "+" .. tag }))
    end
    return
  end

  -- Restore only windows that this mode originally floated
  for _, value in ipairs(window.tags) do
    if value == tag then
      hl.dispatch(hl.dsp.window.tag({ window = window, tag = "-" .. tag }))
      hl.dispatch(hl.dsp.window.float({ window = window, action = "unset" }))
      return
    end
  end
end

function toggleFloatingWorkspace()
  local ws = hl.get_active_special_workspace() or hl.get_active_workspace()
  if not ws then
    return
  end
  local enable = not isEnabled(ws)
  if enable then
    assert(io.open(modeFile(ws), "w")):close()
  else
    assert(os.remove(modeFile(ws)))
  end
  for _, window in ipairs(hl.get_workspace_windows(ws)) do
    applyMode(window, ws)
  end
  hl.dispatch(hl.dsp.event("floatcheck"))
  hl.notification.create({
    text = "Workspace " .. ws.name .. " floating mode " .. (enable and "on" or "off"),
    duration = 1500,
    icon = 1,
  })
end

hl.on("window.open", function(window)
  applyMode(window, window.workspace)
end)
hl.on("window.move_to_workspace", applyMode)
