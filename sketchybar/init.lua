local home = os.getenv("HOME") or "/Users/dominic"
local config_dir = home .. "/.config/sketchybar"

-- SbarLua (sketchybar.so) is installed here by bootstrap/install.sh
package.cpath = home .. "/.local/share/sketchybar_lua/?.so;" .. package.cpath
package.path = config_dir .. "/?.lua;" .. package.path

local sbar = require("sketchybar")
local icon_map = require("icon_map")

local RIFT_CLI = "/opt/homebrew/bin/rift-cli"

local function run(cmd)
  local h = io.popen(cmd .. " 2>/dev/null")
  if not h then return "" end
  local out = h:read("*a") or ""
  h:close()
  return out
end

-- Must match workspace_names in rift/config.toml (same order: Rift switches by index)
local WORKSPACES = {"1","2","3","4","5","6","7","8","9","P","V","Z"}

sbar.bar({
  color          = 0xee1e1e2e,
  position       = "top",
  height         = 36,
  border_width   = 0,
  corner_radius  = 15,
  y_offset       = 0,
  padding_left   = 10,
  padding_right  = 10,
})

sbar.default({
  updates                   = "on",
  ["icon.drawing"]          = "on",
  ["icon.font"]             = "sketchybar-app-font:Regular:16.0",
  ["icon.padding_left"]     = 1,
  ["icon.padding_right"]    = 1,
  ["icon.scroll_duration"]  = 0,
  ["label.font"]            = "JetBrainsMono Nerd Font:Regular:13.0",
  ["label.color"]           = 0xffcdd6f4,
  ["label.padding_left"]    = 6,
  ["label.padding_right"]   = 6,
  ["label.scroll_duration"]  = 0,
  ["background.height"]     = 24,
  ["background.corner_radius"] = 8,
  ["background.color"]      = 0x00000000,
  ["background.drawing"]    = "on",
})

-- Triggered by rift/config.toml's run_on_start subscriptions
sbar.add("event", "rift_workspace_changed")
sbar.add("event", "rift_windows_changed")
sbar.add("event", "rift_layout_changed")
sbar.add("event", "workspace_late_refresh")

-- One `rift-cli query workspaces` call, flattened by jq (ships with macOS) to
-- one line per workspace:  name|is_focused|is_active|layout_mode|app1<TAB>app2...
local QUERY = RIFT_CLI .. " query workspaces | /usr/bin/jq -r '.[] | [.name,"
  .. " (.is_focused|tostring), (.is_active|tostring), (.layout_mode // \"\"),"
  .. " ([.windows[].app_name // empty] | join(\"\\t\"))] | join(\"|\")'"

local function query_rift()
  local focused, visible, windows, layouts = "", {}, {}, {}
  for line in run(QUERY):gmatch("[^\r\n]+") do
    local name, is_f, is_v, layout, apps = line:match("^([^|]*)|([^|]*)|([^|]*)|([^|]*)|(.*)$")
    if name and name ~= "" then
      layouts[name] = layout
      if is_f == "true" then focused = name end
      if is_v == "true" then visible[name] = true end
      for app in apps:gmatch("[^\t]+") do
        windows[#windows + 1] = { workspace = name, ["app-name"] = app }
      end
    end
  end
  return { focused = focused, visible = visible, windows = windows, layouts = layouts }
end

-- Marker after a workspace's name for each non-default layout (traditional shows none)
local LAYOUT_MARK = {
  bsp          = "⊞",
  stack        = "≡",
  master_stack = "◧",
  scrolling    = "↔",
  floating     = "◇",
}

local last_props_sig = {}

local function props_signature(props)
  local keys = {}
  for k in pairs(props) do keys[#keys + 1] = k end
  table.sort(keys)
  local parts = {}
  for _, k in ipairs(keys) do
    parts[#parts + 1] = k .. "=" .. tostring(props[k])
  end
  return table.concat(parts, "\1")
end

local ANIM_CURVE    = "tanh"
local ANIM_DURATION = 8
local first_update  = true

-- Cached authoritative focus/visibility from the last Rift workspace
-- change. `space_windows_change` events (fired while Rift hides/shows a
-- workspace's windows) can transiently report different focus/visibility; we keep using
-- these cached values on icon-only refreshes so the highlight doesn't snap.
local last_focused = ""
local last_visible = {}

local function update_all(mode)
  mode = mode or "full"
  local state = query_rift()

  local ws_icons, occupied = {}, {}
  for _, win in ipairs(state.windows) do
    local ws = tostring(win.workspace or win["workspace"] or "")
    local app = win["app-name"] or win.app_name or ""
    if ws ~= "" then
      occupied[ws] = true
      local icon = icon_map[app]
      if icon and icon ~= "" then
        ws_icons[ws] = ws_icons[ws] or {}
        ws_icons[ws][#ws_icons[ws]+1] = icon
      end
    end
  end

  local focused, visible
  if mode == "full" then
    focused         = state.focused
    visible         = state.visible
    last_focused    = focused
    last_visible    = visible
  else
    focused = last_focused
    visible = last_visible
  end

  local pending = {}
  for _, ws in ipairs(WORKSPACES) do
    local icons = ws_icons[ws] and table.concat(ws_icons[ws], " ") or ""
    -- Keep `icon.drawing = "on"` for every state so the icon layout collapses
    -- via width + color animation instead of snapping. An empty `icon` string
    -- renders zero-width and lets SketchyBar animate the transition smoothly.
    local props = {
      icon                    = icons,
      ["icon.drawing"]        = "on",
      -- Caps+. / Caps+, (rift/cycle-layout.sh) change a workspace's layout
      label                   = LAYOUT_MARK[state.layouts[ws]] and (ws .. " " .. LAYOUT_MARK[state.layouts[ws]]) or ws,
      ["background.drawing"]  = "on",
    }

    if ws == focused then
      props["icon.color"]        = 0xff1e1e2e
      props["label.color"]       = 0xff1e1e2e
      props["background.color"]  = 0xff89b4fa
    elseif visible[ws] then
      props["icon.color"]        = 0xffcdd6f4
      props["label.color"]       = 0xffcdd6f4
      props["background.color"]  = 0x6689b4fa
    elseif occupied[ws] then
      props["icon.color"]        = 0xffcdd6f4
      props["label.color"]       = 0xffcdd6f4
      props["background.color"]  = 0x33ffffff
    else
      props["icon.color"]        = 0xff6c7086
      props["label.color"]       = 0xff6c7086
      props["background.color"]  = 0x00000000
    end

    local sig = props_signature(props)
    if last_props_sig[ws] ~= sig then
      last_props_sig[ws] = sig
      pending[#pending + 1] = { name = "space." .. ws, props = props }
    end
  end

  if #pending == 0 then return false end

  local function apply()
    for _, p in ipairs(pending) do
      sbar.set(p.name, p.props)
    end
  end

  if first_update then
    first_update = false
    apply()
  else
    sbar.animate(ANIM_CURVE, ANIM_DURATION, apply)
  end

  return true
end

for i, ws in ipairs(WORKSPACES) do
  sbar.add("item", "space." .. ws, {
    position     = "left",
    label        = ws,
    icon         = "",
    width        = "dynamic",
    click_script = RIFT_CLI .. " execute workspace switch " .. (i - 1),
  })
end

local trigger = sbar.add("item", "workspace_trigger", {
  drawing = false,
})

local function run_update_all(mode)
  local changed = false
  local ok, result = pcall(update_all, mode)
  if not ok then
    io.stderr:write("workspace update error: " .. tostring(result) .. "\n")
  else
    changed = result == true
  end
  return changed
end

-- Rift's window list can lag behind SketchyBar's events:
--   * Close the last window of an app (⌘W without quitting) → our immediate
--     query still lists the dying window, and no further event fires.
--   * Opening many windows fast → we query before Rift registers them
--     and paint an undercount.
-- After an event burst, fire a self-chaining trailing re-query every 250ms.
-- Each trailing refresh stops chaining as soon as nothing changes, so in the
-- common case we do at most 1–2 extra queries. LATE_MAX_CHAIN caps it even if
-- state keeps changing, so we can't spin forever.
local SKETCHYBAR_BIN = "/opt/homebrew/bin/sketchybar"
local LATE_DELAY_S   = 0.25
local LATE_MAX_CHAIN = 4
local late_chain_left = 0

local function trigger_late_refresh()
  os.execute(
    "( sleep " .. tostring(LATE_DELAY_S) .. " && " .. SKETCHYBAR_BIN ..
    " --trigger workspace_late_refresh ) >/dev/null 2>&1 &"
  )
end

local function schedule_late_refresh()
  if late_chain_left > 0 then return end
  late_chain_left = LATE_MAX_CHAIN
  trigger_late_refresh()
end

-- Rift's own workspace-change is authoritative; refresh everything.
trigger:subscribe({ "rift_workspace_changed" }, function(env)
  run_update_all("full")
  schedule_late_refresh()
end)

-- `rift_windows_changed` comes from Rift when a workspace gains/loses windows.
-- `space_windows_change` fires on macOS window open/close events, including
-- while Rift hides a workspace offscreen. `front_app_switched` catches the
-- "closed all windows of an app but the app stays running" case, where the
-- others sometimes leave a stale icon because Rift hasn't dropped the window
-- yet when we query. All run in icons-only mode, reusing the last known
-- focused/visible set so the highlight doesn't snap mid-switch.
trigger:subscribe({
  "rift_windows_changed",
  "rift_layout_changed",
  "space_windows_change",
  "front_app_switched",
}, function(env)
  run_update_all("icons")
  schedule_late_refresh()
end)

trigger:subscribe({ "workspace_late_refresh" }, function(env)
  local changed = run_update_all("icons")
  late_chain_left = late_chain_left - 1
  if changed and late_chain_left > 0 then
    trigger_late_refresh()
  else
    late_chain_left = 0
  end
end)

run_update_all("full")
sbar.event_loop()
