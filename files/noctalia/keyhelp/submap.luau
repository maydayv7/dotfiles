local function render(name)
  if type(name) ~= "string" or name == "" then
    barWidget.setVisible(false)
    return
  end
  barWidget.render(ui.label({ text = name, fontWeight = "medium" }))
  barWidget.setVisible(true)
end

noctalia.state.watch("submap", render)
render(noctalia.state.get("submap"))
