local touchpadsEnabled = true
return function()
  local found = false
  for _, device in ipairs(hl.get_devices()) do
    if device.type == "pointer" and device.name:find("touchpad", 1, true) then
      hl.device({ name = device.name, enabled = not touchpadsEnabled })
      found = true
    end
  end
  local message = "No touchpad found"
  if found then
    touchpadsEnabled = not touchpadsEnabled
    message = touchpadsEnabled and "Touchpad enabled" or "Touchpad disabled"
  end
  hl.notification.create({ text = message, duration = 1500, icon = 1 })
end
