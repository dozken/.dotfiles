-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Typo-tolerant save/quit commands
vim.api.nvim_create_user_command("W", "w<bang>", { bang = true })
vim.api.nvim_create_user_command("Wa", "wa<bang>", { bang = true })
vim.api.nvim_create_user_command("WA", "wa<bang>", { bang = true })
vim.api.nvim_create_user_command("Wq", "wq<bang>", { bang = true })
vim.api.nvim_create_user_command("WQ", "wq<bang>", { bang = true })
vim.api.nvim_create_user_command("Wqa", "wqa<bang>", { bang = true })
vim.api.nvim_create_user_command("WQA", "wqa<bang>", { bang = true })
vim.api.nvim_create_user_command("Q", "q<bang>", { bang = true })
vim.api.nvim_create_user_command("Qa", "qa<bang>", { bang = true })
vim.api.nvim_create_user_command("QA", "qa<bang>", { bang = true })

-- Secrets: never leave plaintext copies in swap, undo or ShaDa (registers).
vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
  group = vim.api.nvim_create_augroup("secret_files", { clear = true }),
  pattern = {
    ".env",
    ".env.*",
    "*.env",
    "*.key",
    "*.pem",
    "*.p12",
    "*.pfx",
    "*secret*",
    "keys.txt",
    ".netrc",
    ".npmrc",
  },
  callback = function(ev)
    vim.bo[ev.buf].swapfile = false
    vim.bo[ev.buf].undofile = false
    vim.o.shadafile = "NONE" -- for the rest of this session
  end,
})

-- Prose: no spell squiggles (<leader>us turns them on), plain line numbers.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("markdown_look", { clear = true }),
  pattern = { "markdown", "markdown.mdx" },
  callback = function(ev)
    vim.opt_local.spell = false
    vim.opt_local.relativenumber = false
    vim.b[ev.buf].snacks_indent = false -- no indent guides in prose
    vim.keymap.set("n", "gd", function()
      require("config.mdlink").follow()
    end, { buffer = ev.buf, desc = "Follow Link" })
  end,
})
