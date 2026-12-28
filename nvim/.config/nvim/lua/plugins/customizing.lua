return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    opts = { transparent_background = true },
  },
  {
    "nvim-mini/mini.icons",
    opts = {
      extension = {
        templ = { glyph = "", hl = "MiniIconsOrange" },
      },
    },
  },
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          explorer = {
            hidden = true,
            ignored = true,
            exclude = { ".git", ".DS_Store" },
            layout = { layout = { position = "right" } },
          },
        },
      },
    },
  },
}
