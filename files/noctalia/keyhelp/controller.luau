local model = require("./lib/model.luau")
local controller = require("./lib/controller.luau")
local panelId = "maydayv7/keyhelp:panel"

-- Share one Umbriel subscription
noctalia.state.set("submap", "")
if noctalia.compositor.name() == "umbriel" then
  noctalia.compositor.subscribe({ events = { "submap" } }, function(event, data)
    if event == "submap" then
      noctalia.state.set("submap", data or "")
    elseif event == "reset" or event == "error" then
      noctalia.state.set("submap", "")
    end
  end)
end

local function detect(compositor, done)
  local argv = { noctalia.getConfig("umbriel_path"), "focused-window", "--json" }
  local accepted = noctalia.runAsync(argv, function(result)
    if result.exitCode ~= 0 or result.timedOut or result.stdoutTruncated then
      noctalia.log("Keyhelp: focused application unavailable; using Desktop")
      done({})
      return
    end
    local window = noctalia.json.decode(result.stdout)
    done(model.appIds(window))
  end)
  if not accepted then
    done({})
  end
end

local control = controller.new({
  detect = detect,
  open = function(context)
    noctalia.state.set("context", context)
    noctalia.togglePanel(panelId)
  end,
  close = function()
    noctalia.togglePanel(panelId)
  end,
}, noctalia.state.get("panel_open") == true)

noctalia.state.watch("panel_open", function(open)
  control.lifecycle(open == true)
end)

function onIpc(event, payload)
  if event == "toggle" and not control.toggle(payload) then
    noctalia.log("Keyhelp: toggle requires umbriel")
  end
end

function onExit()
  control.stop()
end
