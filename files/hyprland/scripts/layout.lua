local function whenScrolling(scrolling, fallback)
  return function()
    if hl.get_config("general.layout") == "scrolling" then
      hl.dispatch(scrolling)
    else
      hl.dispatch(fallback)
    end
  end
end

local function toggle()
  local layout = hl.get_config("general.layout") == "scrolling" and "dwindle" or "scrolling"
  hl.config({ general = { layout = layout } })
  hl.dispatch(hl.dsp.event("layout:" .. layout))
end

return { whenScrolling = whenScrolling, toggle = toggle }
