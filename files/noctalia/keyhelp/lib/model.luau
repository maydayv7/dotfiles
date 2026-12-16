local M = {}

local function text(value)
  return type(value) == "string" and value:find("%S") ~= nil
end

local function array(value)
  if type(value) ~= "table" then
    return false
  end
  local count = 0
  for key in pairs(value) do
    if type(key) ~= "number" or key < 1 or key % 1 ~= 0 then
      return false
    end
    count = count + 1
  end
  return count == #value
end

local separators = { ["or"] = true, ["/"] = true, ["and"] = true, ["then"] = true }
local keyNames = {
  XF86AudioPlay = "Play / Pause",
  XF86AudioPrev = "Previous Track",
  XF86AudioNext = "Next Track",
  XF86AudioMute = "Mute",
  XF86AudioMicMute = "Mic Mute",
  XF86AudioRaiseVolume = "Volume Up",
  XF86AudioLowerVolume = "Volume Down",
  XF86MonBrightnessUp = "Brightness Up",
  XF86MonBrightnessDown = "Brightness Down",
  XF86KbdBrightnessUp = "Keyboard Light Up",
  XF86KbdBrightnessDown = "Keyboard Light Down",
  XF86Calculator = "Calculator",
  XF86TouchpadToggle = "Touchpad Toggle",
}

function M.keyLabel(key)
  if keyNames[key] then
    return keyNames[key]
  end
  if key:sub(1, 4) == "XF86" and #key > 4 then
    local label = key:sub(5):gsub("(%u)(%u%l)", "%1 %2"):gsub("([%l%d])(%u)", "%1 %2"):gsub("_", " ")
    return label
  end
  return key
end

local modifiers = { SUPER = true, CTRL = true, SHIFT = true, ALT = true }
local keyAliases = {
  backtick = "`",
  grave = "`",
  control = "ctrl",
  ["return"] = "enter",
  escape = "esc",
  delete = "del",
  pageup = "pgup",
  pagedown = "pgdown",
}

local function normalizeKey(key)
  local lower = key:lower()
  return keyAliases[lower] or lower
end

local searchNames = {}
for alias, name in pairs(keyAliases) do
  searchNames[name] = (searchNames[name] or name) .. " " .. alias
end

local function rangeBounds(label)
  return label:match("^(%d)%-(%d)$")
end

local function inRange(label, digit)
  local first, last = rangeBounds(label)
  return first and digit:match("^%d$") and first <= digit and digit <= last
end

function M.keyTokens(keys, digit)
  local tokens, start = {}, 1
  while start <= #keys do
    local finish = start
    while keys[finish + 1] == "or" or keys[finish + 1] == "/" do
      finish = finish + 2
    end
    local first = keys[start]
    local shared = #first - 1
    for index = 1, shared do
      if not modifiers[first[index]] then
        shared = 0
        break
      end
    end
    if modifiers[first[#first]] then
      shared = 0
    end
    for partIndex = start + 2, finish, 2 do
      local chord = keys[partIndex]
      if #chord ~= #first or modifiers[chord[#chord]] then
        shared = 0
      end
      for index = 1, shared do
        if chord[index] ~= first[index] then
          shared = 0
          break
        end
      end
    end
    for partIndex = start, finish, 2 do
      local from = partIndex == start and 1 or shared + 1
      for keyIndex = from, #keys[partIndex] do
        local key = keys[partIndex][keyIndex]
        table.insert(tokens, {
          key = digit and inRange(key, digit) and digit or key,
          connector = keyIndex > from and "+" or (partIndex > 1 and keys[partIndex - 1] or nil),
        })
      end
    end
    start = finish + 2
  end
  return tokens
end

local directions = { "left", "right", "up", "down" }

local function prepareKeys(keys, keySet)
  if not array(keys) or #keys == 0 or #keys % 2 == 0 then
    return nil
  end
  local words, chords = {}, {}
  for index, part in ipairs(keys) do
    if index % 2 == 0 then
      if type(part) ~= "string" or not separators[part] then
        return nil
      end
      table.insert(words, part)
    else
      if not array(part) or #part == 0 then
        return nil
      end
      local names = {}
      for _, key in ipairs(part) do
        if not text(key) then
          return nil
        end
        local name = normalizeKey(key)
        local first, last = rangeBounds(name)
        keySet[name], names[name] = true, true
        if name == "arrow" then
          for _, direction in ipairs(directions) do
            keySet[direction], names[direction] = true, true
          end
        elseif first then
          for digit = tonumber(first), tonumber(last) do
            names[tostring(digit)] = true
          end
        end
        table.insert(words, searchNames[name] or name)
        local label = M.keyLabel(key)
        if label ~= key then
          table.insert(words, label)
        end
      end
      table.insert(chords, { names = names, size = #part })
    end
  end
  return { text = table.concat(words, " "), chords = chords }
end

function M.prepare(data)
  if type(data) ~= "table" or data.version ~= 2 or not array(data.pages) or #data.pages == 0 then
    return nil, "Expected version 2 and a nonempty pages array"
  end
  local aliases, desktops = {}, {}
  for pageIndex, page in ipairs(data.pages) do
    if
      type(page) ~= "table"
      or not text(page.name)
      or not array(page.groups)
      or #page.groups == 0
      or not array(page.aliases)
    then
      return nil, "Invalid page at position " .. pageIndex
    end
    page.id = tostring(pageIndex)
    page.keySet, page.rows, page.words = nil, nil, nil
    if page.compositor ~= nil then
      if page.compositor ~= "umbriel" or desktops[page.compositor] then
        return nil, "Invalid or duplicate Desktop compositor"
      end
      desktops[page.compositor] = true
    end
    for _, alias in ipairs(page.aliases) do
      if not text(alias) or aliases[alias:lower()] then
        return nil, "Invalid or duplicate app alias"
      end
      aliases[alias:lower()] = true
    end
  end
  if not desktops.umbriel then
    return nil, "The Umbriel Desktop page is required"
  end
  return data
end

local function preparePage(page)
  local keySet, rows, words = {}, {}, {}
  for groupIndex, group in ipairs(page.groups) do
    if type(group) ~= "table" or not text(group.name) or not array(group.entries) or #group.entries == 0 then
      return "Invalid group at position " .. groupIndex .. " in " .. page.name
    end
    group.id = tostring(groupIndex)
    for entryIndex, entry in ipairs(group.entries) do
      local parsed = type(entry) == "table" and prepareKeys(entry.keys, keySet) or nil
      if
        not parsed
        or not text(entry.description)
        or (entry.gap_before ~= nil and type(entry.gap_before) ~= "boolean")
      then
        return "Invalid entry at position " .. entryIndex .. " in " .. page.name .. "/" .. group.name
      end
      local searchText = table.concat({ page.name, group.name, parsed.text, entry.description }, " "):lower()
      for word in searchText:gmatch("%a+") do
        words[word] = true
      end
      table.insert(rows, {
        page = page,
        group = group,
        entry = entry,
        key = page.id .. "/" .. group.id .. "/" .. entryIndex,
        chords = parsed.chords,
        searchText = searchText,
      })
    end
  end
  page.keySet, page.rows, page.words = keySet, rows, words
  return nil
end

function M.pages(data, compositor)
  local result = {}
  for _, page in ipairs(data.pages) do
    if page.compositor == nil or page.compositor == compositor then
      table.insert(result, page)
    end
  end
  return result
end

function M.selectPage(pages, appIds)
  for _, appId in ipairs(appIds or {}) do
    for _, page in ipairs(pages) do
      for _, alias in ipairs(page.aliases) do
        if appId:lower() == alias:lower() then
          return page.id
        end
      end
    end
  end
  for _, page in ipairs(pages) do
    if page.compositor then
      return page.id
    end
  end
  return pages[1].id
end

function M.appIds(window)
  if type(window) == "table" and text(window.app_id) then
    return { window.app_id }
  end
  return {}
end

local function wordCost(term: string, word: string)
  local difference = #word - #term
  if difference < -1 or #word < 3 then
    return nil
  end
  if difference <= 1 then
    local i = 1
    while i <= #term and term:byte(i) == word:byte(i) do
      i = i + 1
    end
    local termTail = difference == 1 and i or i + 1
    local wordTail = difference == -1 and i or i + 1
    if term:sub(termTail) == word:sub(wordTail) then
      return difference == 0 and 2 or 1
    end
    if
      difference == 0
      and term:byte(i) == word:byte(i + 1)
      and term:byte(i + 1) == word:byte(i)
      and term:sub(i + 2) == word:sub(i + 2)
    then
      return 1
    end
  elseif term:byte(1) == word:byte(1) then
    local pos = 1
    for i = 2, #term do
      pos = word:find(term:sub(i, i), pos + 1, true)
      if not pos then
        return nil
      end
    end
    return difference + 1
  end
  return nil
end

local modifierPrefixes = {}
for modifier in pairs(modifiers) do
  local name = modifier:lower()
  for length = 3, #name - 1 do
    modifierPrefixes[name:sub(1, length)] = name
  end
end

local function correctTerms(page, terms)
  local changed = false
  for i, term in ipairs(terms) do
    if #term < 3 or not term:match("^%a+$") or page.words[term] or page.keySet[term] then
      continue
    end
    if modifiers[term:upper()] or modifierPrefixes[term] then
      continue
    end
    local best, match = math.huge, nil
    for word in pairs(page.words) do
      local cost = wordCost(term, word)
      if cost and cost < best then
        best, match = cost, word
      elseif cost == best then
        match = nil
      end
    end
    if match then
      terms[i], changed = match, true
    end
  end
  return changed
end

local function parseChord(terms, keySet)
  if #terms < 2 then
    return nil
  end
  local names, key = {}, nil
  for _, term in ipairs(terms) do
    local name = modifierPrefixes[term] or normalizeKey(term)
    if not modifiers[name:upper()] then
      if key or (#name > 1 and not keySet[name]) then
        return nil
      end
      key = name
    end
    names[name] = true
  end
  if not key then
    return nil
  end
  return names, key
end

local function includes(chord, names)
  for name in pairs(names) do
    if not chord.names[name] then
      return false
    end
  end
  return true
end

local function matchesText(haystack, terms)
  for _, term in ipairs(terms) do
    if not haystack:find(term, 1, true) then
      return false
    end
  end
  return true
end

local function findRows(page, terms)
  local names, key = parseChord(terms, page.keySet)
  local result, best = {}, math.huge
  for _, row in ipairs(page.rows) do
    if names then
      local size = math.huge
      for _, chord in ipairs(row.chords) do
        if includes(chord, names) then
          size = math.min(size, chord.size)
        end
      end
      if size == math.huge or size > best then
        continue
      end
      if size < best then
        table.clear(result)
        best = size
      end
      if key:match("^%d$") then
        row = table.clone(row)
        row.digit = key
      end
    elseif not matchesText(row.searchText, terms) then
      continue
    end
    table.insert(result, row)
  end
  return result
end

local function searchPage(page, query)
  if not page.rows then
    local err = preparePage(page)
    if err then
      return {}, err
    end
  end
  local terms = {}
  query = query:lower():gsub("%s+$", "")
  for term in query:gmatch("[^%s+]+") do
    table.insert(terms, term)
  end
  -- Treat the final plus in "Ctrl++" or "Ctrl +" as a key
  if query == "+" or query:find("[%s+]%+$") then
    table.insert(terms, "+")
  end
  if #terms == 0 then
    return page.rows
  end
  local result = findRows(page, terms)
  if #result == 0 and correctTerms(page, terms) then
    return findRows(page, terms)
  end
  return result
end

function M.search(pages, selected, query)
  for _, page in ipairs(pages) do
    if page.id == selected then
      return searchPage(page, query)
    end
  end
  return {}
end

return M
