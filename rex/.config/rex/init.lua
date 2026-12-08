-- Rex config migrated from tmux (~/.config/tmux/tmux.conf) and WezTerm (~/.config/wezterm/wezterm.lua).

-- tmux: prefix ctrl+a
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })            -- tmux.conf:10
rex.bind("ctrl+a>r", "client.config.reload")                              -- tmux.conf:14
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" })        -- tmux.conf:18
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })                -- tmux.conf:20
rex.bind("ctrl+a>x", "pane.close")                                        -- tmux.conf:22
rex.bind("ctrl+a>j", "pane.resize", { amount = 5, direction = "down" })   -- tmux.conf:24
rex.bind("ctrl+a>k", "pane.resize", { amount = 5, direction = "up" })     -- tmux.conf:25
rex.bind("ctrl+a>l", "pane.resize", { amount = 5, direction = "right" })  -- tmux.conf:26
rex.bind("ctrl+a>h", "pane.resize", { amount = 5, direction = "left" })   -- tmux.conf:27
rex.bind("ctrl+a>m", "pane.zoom")                                         -- tmux.conf:28
rex.bind("ctrl+a>space", "pane.balance")
rex.bind("ctrl+a>[", "client.tab.previous")                               -- tmux.conf:37
rex.bind("ctrl+a>]", "client.tab.next")                                   -- tmux.conf:38

-- tmux: repeatable bindings (bind -r), in mode "repeat"
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+a>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("repeat/j", "pane.resize", { amount = 5, direction = "down" })   -- tmux.conf:24
rex.bind("repeat/k", "pane.resize", { amount = 5, direction = "up" })     -- tmux.conf:25
rex.bind("repeat/l", "pane.resize", { amount = 5, direction = "right" })  -- tmux.conf:26
rex.bind("repeat/h", "pane.resize", { amount = 5, direction = "left" })   -- tmux.conf:27
rex.bind("repeat/m", "pane.zoom")                                         -- tmux.conf:28
rex.bind("repeat/[", "client.tab.previous")                               -- tmux.conf:37
rex.bind("repeat/]", "client.tab.next")                                   -- tmux.conf:38

-- WezTerm
rex.bind("cmd+f", "client.window.fullscreen.toggle")                      -- wezterm.lua:53-57 (replaces Rex default: find)
