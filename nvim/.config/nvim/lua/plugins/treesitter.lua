return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      -- highlighting for languages LazyVim does not include by default
      ensure_installed = { "css", "dockerfile", "go", "json5", "rust", "scss", "sql" },
    },
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    opts = {
      -- the pinned heading covers text in prose files
      on_attach = function(buf)
        return vim.bo[buf].filetype ~= "markdown"
      end,
    },
  },
}
