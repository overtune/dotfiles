-- Rex configuration, migrated from tmux (~/.tmux.conf), Alacritty and iTerm2.

-- tmux (~/.tmux.conf), prefix ctrl+b
rex.bind("ctrl+b>ctrl+a", "pane.send_key", { key = "ctrl+b" })                        -- :15
rex.bind("ctrl+b>r", "client.config.reload")                                          -- :25
-- tmux :28 layout: a right column 60 columns wide, split in two; focus stays on the left pane.
-- The work is done by scripts/dev-layout.sh, which reads the pane width and splits with a matching ratio.
rex.action{
  name = "dev_layout",
  title = "Dev Layout",
  run = function(ctx, args)
    rex.exec{ os.getenv("HOME") .. "/.config/rex/scripts/dev-layout.sh", ctx.block_id, ctx.session_id, "60" }
  end,
}
rex.bind("ctrl+b>e", "dev_layout")                                                    -- :28
rex.bind("ctrl+a>e", "dev_layout")
rex.bind("ctrl+b>w", "session.switch")                                                -- :29
rex.bind("ctrl+b>q", "pane.close_others")                                             -- :32
-- Pane focus on ctrl+a (tmux's prefix2) instead of ctrl+b, by request
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })                            -- :38
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })                            -- :39
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })                              -- :40
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })                           -- :41
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })                        -- ctrl+a twice sends ctrl+a
rex.bind("ctrl+a>m", "pane.zoom")                                                     -- toggle zoom
rex.bind("ctrl+b>shift+h", "pane.resize", { amount = 10, direction = "left" })        -- :47
rex.bind("ctrl+b>shift+j", "pane.resize", { amount = 10, direction = "down" })        -- :48
rex.bind("ctrl+b>shift+k", "pane.resize", { amount = 10, direction = "up" })          -- :49
rex.bind("ctrl+b>shift+l", "pane.resize", { amount = 11, direction = "right" })       -- :50
rex.bind("ctrl+b>m", "pane.zoom")                                                     -- :53

-- Vim-style pane focus alongside Rex's alt+cmd+arrows
rex.bind("alt+cmd+h", "pane.focus", { direction = "left" })
rex.bind("alt+cmd+j", "pane.focus", { direction = "down" })
rex.bind("alt+cmd+k", "pane.focus", { direction = "up" })
rex.bind("alt+cmd+l", "pane.focus", { direction = "right" })

-- Tab switching on cmd+arrows (replaces Rex's default start/end of line in the shell)
rex.bind("cmd+left", "client.tab.previous")
rex.bind("cmd+right", "client.tab.next")

-- Repeat mode for tmux's bind -r bindings: ctrl+b then ctrl+r enters, enter or escape leaves.
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+b>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("repeat/shift+h", "pane.resize", { amount = 10, direction = "left" })        -- :47
rex.bind("repeat/shift+j", "pane.resize", { amount = 10, direction = "down" })        -- :48
rex.bind("repeat/shift+k", "pane.resize", { amount = 10, direction = "up" })          -- :49
rex.bind("repeat/shift+l", "pane.resize", { amount = 11, direction = "right" })       -- :50
