return {
  { "akinsho/bufferline.nvim", enabled = false },
  { "folke/tokyonight.nvim", enabled = false }, -- catppuccin is the theme

  -- Claude writes the code; nvim is for reading it. No language servers,
  -- linters or formatters, so nothing loads or scans in the background.
  { "neovim/nvim-lspconfig", enabled = false },
  { "mason-org/mason.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },
  { "mfussenegger/nvim-lint", enabled = false },
  { "stevearc/conform.nvim", enabled = false },
  { "folke/lazydev.nvim", enabled = false },
  { "folke/trouble.nvim", enabled = false },
}
