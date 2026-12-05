local terminal = "com.superlogical.terminal"

local favorite_dirs = {
  { title = "Configs", path = "~/repos/configs" },
  { title = "Work",    path = "~/work" },
}

local agents = {
  { id = "codex",  title = "Codex" },
  { id = "claude", title = "Claude" },
  { id = "agy",    title = "Antigravity" },
  { id = "grok",   title = "Grok Build" },
  { id = "oc",     title = "OpenCode" },
  { id = "pi",     title = "Pi" },
}

-- Use the shell launcher verbatim to preserve its account and flags.
local function profile(title, launcher)
  return { id = launcher, title = title, detail = launcher }
end

local profiles = {
  codex = {
    profile("Shared proxy", "cx"),
    profile("Direct", "cxd"),
    profile("Native defaults", "codex"),
  },
  claude = {
    profile("Shared proxy", "cc"),
    profile("Work proxy", "ccw"),
    profile("Work direct", "ccwd"),
    profile("Personal proxy", "ccp"),
    profile("Personal direct", "claude-personal-direct"),
    profile("Native defaults", "claude"),
  },
}

local function answer(value, reason, detail)
  if value == nil and reason ~= "cancelled" and reason ~= "timeout" then
    error(detail or ("Rex could not show the picker (" .. tostring(reason) .. ")."), 0)
  end
  return value
end

local function choose_directory(cwd)
  local current = cwd
  local listing, problem
  while true do
    local items = {
      { id = "use", title = listing and "Use this folder" or "Current directory",
        subtitle = current, icon = "folder" },
    }
    if listing then
      if current ~= "/" then
        items[#items + 1] = { id = "..", title = "Up one folder", detail = "..", icon = "folder" }
      end
      local entries = listing.entries or {}
      table.sort(entries, function(a, b)
        local a_hidden, b_hidden = a.name:sub(1, 1) == ".", b.name:sub(1, 1) == "."
        if a_hidden ~= b_hidden then return b_hidden end
        return a.name:lower() < b.name:lower()
      end)
      for _, entry in ipairs(entries) do
        items[#items + 1] = { id = "./" .. entry.name, title = entry.name, icon = "folder" }
      end
    else
      items[#items + 1] = { id = "browse", title = "Browse folders…", icon = "folder" }
      for _, dir in ipairs(favorite_dirs) do
        items[#items + 1] = { id = dir.path, title = dir.title, subtitle = dir.path, icon = "star" }
      end
    end

    local choice = answer(rex.ui.pick{
      title = problem or (listing and current or "Working directory"),
      placeholder = listing and "Filter folders or go to a path" or "Filter favorites or enter a path",
      allow_other = true, items = items,
    })
    if choice == nil then return end

    local explore = choice == "browse" or (listing and choice ~= "use")
    local path
    if type(choice) == "table" then path = choice.text
    elseif choice == "use" or choice == "browse" then path = current
    else path = choice end
    if path ~= "~" and path:sub(1, 2) ~= "~/" and path:sub(1, 1) ~= "/" then
      path = current .. "/" .. path
    end
    -- Rex palettes hold 2,000 rows, including Use this folder and Up one folder.
    local dir = assert(rex.block.call(terminal, "list_dir", { path = path, limit = explore and 1998 or 1 }))
    if dir.status == "ok" then
      if not explore then return dir.path end
      current, listing, problem = dir.path, dir, nil
    else
      problem = "Can’t open " .. path .. " — choose another folder"
    end
  end
end

local function pane(cwd, launcher)
  local opts = { cwd = cwd }
  if launcher then opts.initial_input = launcher .. "\n" end
  return rex.layout.block{ flavor = terminal .. ".shell", options = opts }
end

rex.action{
  name = "new_agent_tab",
  title = "New Agent Tab…",
  keywords = "agent workspace split shell directory profile",
  run = function(ctx)
    if not rex.ui then
      error("New Agent Tab needs the updated Rex server. Use Restart Server… when ready.", 0)
    end
    local process = assert(rex.block.call(terminal, "process", {}))
    local cwd = assert(process.foreground and process.foreground.cwd,
      "Rex could not read the focused process’s working directory.")
    local dir = choose_directory(cwd)
    if not dir then return end
    local agent = answer(rex.ui.pick{
      title = "Choose an agent", placeholder = "Filter agents", items = agents,
    })
    if not agent then return end
    local launcher = agent
    if profiles[agent] then
      launcher = answer(rex.ui.pick{
        title = "Choose a profile", placeholder = "Filter profiles", items = profiles[agent],
      })
      if not launcher then return end
    end
    local label = launcher .. " · " .. (dir:match("([^/]+)/?$") or "/")
    local tab = assert(rex.session.new_window{
      window_label = #label <= 128 and label or launcher,
      layout = rex.layout.horizontal(0.5, pane(dir, launcher), pane(dir)),
    })
    rex.client.queue("session.select", { session_id = ctx.session_id, window_id = tab.window_id })
    return tab.window_id
  end,
}

rex.bind("shift+cmd+t", "new_agent_tab")
