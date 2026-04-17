local WS = arg[1]
local NAME = os.getenv("NAME")

if not WS or WS == "" or not NAME or NAME == "" then
  os.exit(0)
end

local function prepend_path(current, extra)
  if not extra or extra == "" then
    return current
  end
  if not current or current == "" then
    return extra
  end
  return extra .. ";" .. current
end

-- Keep explicit Nix store paths here because sketchybar may not inherit
-- the full user environment when launching script commands.
package.cpath = prepend_path(package.cpath, "/nix/store/4glk37rhzzjw2in9nmw7mw9ksnxwvf9k-lua5.4-sbarLua-0-unstable-2024-08-12/lib/lua/5.4/?.so")
package.path = prepend_path(package.path, "/nix/store/l82vyh11p5raax30mv9c9wiv02i2k552-aerospacelua-751234b/share/lua/5.4/?.lua")

local ok_sbar, sbar = pcall(require, "sketchybar")
if not ok_sbar then
  io.stderr:write("aerospace_workspace.lua: failed to load sketchybar module\n")
  os.exit(0)
end

local function trim(s)
  return (s or ""):gsub("^%s+", ""):gsub("%s+$", "")
end

local function parse_bool(value)
  if value == true or value == 1 then
    return true
  end
  if type(value) == "string" then
    local normalized = value:lower()
    return normalized == "true" or normalized == "1" or normalized == "yes" or normalized == "on"
  end
  return false
end

local function workspace_key(value)
  return tostring(value or "")
end

local function run_command(cmd)
  local handle = io.popen(cmd .. " 2>/dev/null")
  if not handle then
    return ""
  end
  local output = handle:read("*a") or ""
  handle:close()
  return output
end

local function lines_to_set(text)
  local set = {}
  for line in (text or ""):gmatch("[^\r\n]+") do
    local key = trim(line)
    if key ~= "" then
      set[key] = true
    end
  end
  return set
end

local function split_lines(text)
  local out = {}
  for line in (text or ""):gmatch("[^\r\n]+") do
    out[#out + 1] = line
  end
  return out
end

local function load_icon_map(path)
  local map = {}
  local file = io.open(path, "r")
  if not file then
    return map
  end

  for line in file:lines() do
    local app_name, icon = line:match('^%s*"([^"]+)"%)%s*icon_result="([^"]*)"')
    if app_name and icon then
      map[app_name] = icon
    end
  end

  file:close()
  return map
end

local function collect_icons(icon_map, windows)
  local icons = {}
  local occupied = {}

  for _, window in ipairs(windows or {}) do
    local workspace = workspace_key(window.workspace or window["workspace"])
    if workspace ~= "" then
      occupied[workspace] = true
    end

    if workspace == workspace_key(WS) then
      local app_name = window["app-name"] or window.app_name or window.appName
      if app_name and app_name ~= "" then
        local icon = icon_map[app_name]
        if icon and icon ~= "" then
          icons[#icons + 1] = icon
        end
      end
    end
  end

  return table.concat(icons, " "), occupied
end

local function query_via_aerospacelua()
  local ok_mod, aerospace_mod = pcall(require, "aerospace")
  if not ok_mod then
    return nil
  end

  local ok_client, client = pcall(function()
    if type(aerospace_mod.new) == "function" then
      return aerospace_mod.new()
    end
    return aerospace_mod
  end)

  if not ok_client or not client then
    return nil
  end

  local focused = ""
  local visible = {}

  local ok_ws, workspaces = pcall(function()
    if type(client.query_workspaces) == "function" then
      return client:query_workspaces()
    end
    return {}
  end)

  if ok_ws and type(workspaces) == "table" then
    for _, ws in ipairs(workspaces) do
      local name = workspace_key(ws.workspace or ws["workspace"])
      local is_focused = ws["workspace-is-focused"]
        or ws.workspace_is_focused
        or ws.focused
      local is_visible = ws["workspace-is-visible"]
        or ws.workspace_is_visible
        or ws.visible

      if name ~= "" and parse_bool(is_visible) then
        visible[name] = true
      end
      if name ~= "" and parse_bool(is_focused) then
        focused = name
      end
    end
  else
    local ok_current, current = pcall(function()
      if type(client.list_current) == "function" then
        return client:list_current()
      end
      return ""
    end)
    if ok_current then
      focused = trim(tostring(current))
    end
  end

  local ok_windows, windows = pcall(function()
    if type(client.query_windows) == "function" then
      return client:query_windows({ all = true })
    end
    if type(client.list_all_windows) == "function" then
      return client:list_all_windows()
    end
    return {}
  end)

  if not ok_windows or type(windows) ~= "table" then
    windows = {}
  end

  return {
    focused = focused,
    visible = visible,
    windows = windows,
  }
end

local function query_via_cli()
  local focused = trim(run_command("aerospace list-workspaces --focused | head -n 1"))
  local visible = lines_to_set(run_command("aerospace list-workspaces --monitor all --visible"))

  local windows = {}
  for _, line in ipairs(split_lines(run_command("aerospace list-windows --all --format '%{workspace}|%{app-name}'"))) do
    local ws, app = line:match("^([^|]+)|(.+)$")
    if ws and app then
      windows[#windows + 1] = { workspace = trim(ws), ["app-name"] = trim(app) }
    end
  end

  return {
    focused = focused,
    visible = visible,
    windows = windows,
  }
end

local state = query_via_aerospacelua() or query_via_cli()
local icon_map = load_icon_map(os.getenv("HOME") .. "/.config/sketchybar/icon_map.sh")
local icons, occupied = collect_icons(icon_map, state.windows)

local icon_drawing = (icons ~= "") and "on" or "off"
local ws_key = workspace_key(WS)

local props = {
  icon = icons,
  ["icon.drawing"] = icon_drawing,
  label = ws_key,
  ["background.drawing"] = "on",
}

if ws_key == workspace_key(state.focused) then
  props["icon.color"] = 0xff1e1e2e
  props["label.color"] = 0xff1e1e2e
  props["background.color"] = 0xff89b4fa
elseif state.visible[ws_key] then
  props["icon.color"] = 0xffcdd6f4
  props["label.color"] = 0xffcdd6f4
  props["background.color"] = 0x6689b4fa
elseif occupied[ws_key] then
  props["icon.color"] = 0xffcdd6f4
  props["label.color"] = 0xffcdd6f4
  props["background.color"] = 0x33ffffff
else
  props.icon = ""
  props["icon.drawing"] = "off"
  props["icon.color"] = 0xff6c7086
  props["label.color"] = 0xff6c7086
  props["background.color"] = 0x00000000
end

sbar.set(NAME, props)
