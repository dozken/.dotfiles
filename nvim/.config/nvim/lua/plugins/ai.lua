-- Keymaps come from the ai.claudecode extra (<leader>a).
return {
  {
    "coder/claudecode.nvim",
    -- "auto" runs Claude in a Rex pane beside Neovim, or in a split elsewhere.
    opts = { terminal = { provider = "auto", split_side = "right", split_width_percentage = 0.4 } },
  },
}
