return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      heading = {
        icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
      },
      code = {
        width = "full",
        left_pad = 2,
        border = "thin",
      },
      bullet = { icons = { "•", "◦", "▪", "▫" } },
      -- keep wrapped list items and quotes aligned with their text
      win_options = {
        breakindent = { default = false, rendered = true },
        breakindentopt = { default = "", rendered = "list:-1" },
        linebreak = { default = false, rendered = true },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters = {
        -- fallback rules (no line-length limit); a project's own config still wins
        ["markdownlint-cli2"] = {
          args = { "--config", vim.fn.stdpath("config") .. "/.markdownlint.json", "-" },
        },
      },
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
