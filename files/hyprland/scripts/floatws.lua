local tag = "workspace-floated"

-- Keep the mode for empty workspaces and across config reloads
local function modeFile(ws)
  local runtime = os.getenv("XDG_RUNTIME_DIR")
  local instance = os.getenv("HYPRLAND_INSTANCE_SIGNATURE")
  if not (ws and ws.addressable_name and runtime and instance) then
    return nil
  end
  local key = ws.addressable_name:gsub("([^%w._~-])", function(c)
    return string.format("%%%02X", c:byte())
  end)
  return runtime .. "/hypr/" .. instance .. "/float-workspace-" .. key
end

local function isEnabled(path)
  local file = path and io.open(path, "r")
  if not file then
    return false
  end
  file:close()
  return true
end

local function applyMode(window, enabled)
  if enabled then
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

local function activeWorkspace()
  return hl.get_active_special_workspace() or hl.get_active_workspace()
end

local function enabled()
  return isEnabled(modeFile(activeWorkspace()))
end

local function toggle()
  local ws = activeWorkspace()
  local path = modeFile(ws)
  if not path then
    return
  end
  local enable = not isEnabled(path)
  if enable then
    assert(io.open(path, "w")):close()
  else
    assert(os.remove(path))
  end
  for _, window in ipairs(hl.get_workspace_windows(ws)) do
    applyMode(window, enable)
  end
  hl.dispatch(hl.dsp.event("floatcheck"))
  hl.notification.create({
    text = "Workspace " .. ws.name .. " floating mode " .. (enable and "on" or "off"),
    duration = 1500,
    icon = 1,
  })
end

local function syncWindow(window, ws)
  local path = modeFile(ws)
  if path then
    applyMode(window, isEnabled(path))
  end
end

hl.on("window.open", function(window)
  syncWindow(window, window.workspace)
end)
hl.on("window.move_to_workspace", syncWindow)

return { enabled = enabled, toggle = toggle }
