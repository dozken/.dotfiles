-- Rex config migrated from tmux (~/.config/tmux/tmux.conf) and WezTerm (~/.config/wezterm/wezterm.lua).

-- tmux: prefix ctrl+a
rex.bind("ctrl+a>s", "session.switch")
rex.bind("ctrl+a>w", "session.switch")
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+a>r", "client.config.reload")
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })
rex.bind("ctrl+a>x", "pane.close")
rex.bind("ctrl+a>j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("ctrl+a>k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("ctrl+a>l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("ctrl+a>h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("ctrl+a>m", "pane.zoom")
rex.bind("ctrl+a>space", "pane.balance")
rex.bind("ctrl+a>[", "client.tab.previous")
rex.bind("ctrl+a>]", "client.tab.next")

-- tmux: repeatable bindings (bind -r), in mode "repeat"
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+a>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("repeat/j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("repeat/k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("repeat/l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("repeat/h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("repeat/m", "pane.zoom")
rex.bind("repeat/[", "client.tab.previous")
rex.bind("repeat/]", "client.tab.next")

-- WezTerm
rex.bind("cmd+f", "client.window.fullscreen.toggle")                      -- replaces Rex default: find

-- tmux-sessionizer (ctrl+f or ctrl+a f): pick project dir, switch to / create session named after it
rex.action{
  name     = "sessionizer",
  title    = "Open Project Session…",
  keywords = "project sessionizer fzf",
  args     = { dir = "string?" },
  run      = function(ctx, args)
    local home = os.getenv("HOME")
    local dir = args.dir
    if dir == nil then
      local r, err = rex.exec({ "find", home .. "/work", home .. "/personal", home .. "/projects",
        "-mindepth", "1", "-maxdepth", "1", "-type", "d" }, { timeout = 10 })
      if r == nil then error(err, 0) end
      -- find exits nonzero when one root is missing, so judge by output, not status.
      if r.stdout == "" then error("No project directories found", 0) end
      local items = {}
      for path in r.stdout:gmatch("[^\n]+") do
        table.insert(items, {
          id = path,
          title = path:match("([^/]+)$"),
          subtitle = path:gsub("^" .. home, "~"),
          icon = "folder",
        })
      end
      table.sort(items, function(a, b) return a.title:lower() < b.title:lower() end)
      dir = rex.ui.pick{ title = "Open project", placeholder = "Filter projects", items = items }
      if dir == nil then return end
    end

    dir = dir:gsub("/+$", "")
    local name = dir:match("([^/]+)$"):gsub("%.", "_")
    local list, err = rex.call("session.list")
    if list == nil then error(err, 0) end
    local sid
    for _, s in ipairs(list.sessions or {}) do
      if s.label == name then sid = s.session_id end
    end
    if sid == nil then
      local created, cerr = rex.call("session.create", {
        label = name,
        initial_windows = { {
          layout = rex.layout.block{ flavor = "com.superlogical.terminal.shell", options = { cwd = dir } },
        } },
      })
      if created == nil then error(cerr, 0) end
      sid = created.session_id
    end
    rex.client.queue("session.select", { session_id = sid })
  end,
}
rex.bind("ctrl+a>f", "sessionizer")
rex.bind("ctrl+f", "sessionizer")
rex.bind("ctrl+a>shift+d", "sessionizer", { dir = os.getenv("HOME") .. "/.dotfiles" })  -- hot project

-- tmux-style prefix tab switching (ctrl+a 1..9)
for i = 1, 9 do
  rex.bind("ctrl+a>" .. i, "client.tab.goto", { index = i })
end
