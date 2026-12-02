hl.on("window.minimize", function(window, minimize)
  local ws = window.workspace
  if not ws then
    return
  end
  if minimize then
    if ws.addressable_name ~= "special:minimized" then
      hl.dispatch(hl.dsp.window.move({ window = window, workspace = "special:minimized", follow = false }))
    end
  elseif ws.addressable_name == "special:minimized" then
    local target = hl.get_active_workspace()
    if target then
      hl.dispatch(hl.dsp.window.move({ window = window, workspace = target, follow = true }))
      if hl.get_current_submap() == "minimized" then
        hl.dispatch(hl.dsp.submap("reset"))
      end
    end
  end
end)

local function show()
  if hl.get_workspace("special:minimized") then
    hl.dispatch(hl.dsp.focus({ workspace = "special:minimized" }))
    hl.dispatch(hl.dsp.submap("minimized"))
  else
    hl.notification.create({ text = "No minimized windows present", duration = 1500, icon = 1 })
  end
end

return { show = show }
