local gameMode = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/hyprutils-gamemode"

return function(step)
  local marker = io.open(gameMode, "r")
  if marker then
    marker:close()
    hl.notification.create({ text = "Magnification disabled in Game Mode", duration = 1500, icon = 0 })
    return
  end

  local factor = 1
  if step then
    local current = hl.get_config("cursor.zoom_factor")
    factor = math.max(1, math.min(10, current * 2 ^ step))
  end
  hl.config({ cursor = { zoom_factor = factor } })
end
