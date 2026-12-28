return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "markdown.mdx" },
    opts = {
      -- keep the cursor line formatted too; insert mode shows the raw text
      anti_conceal = { enabled = false },
      heading = {
        sign = false,
        icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
      },
      code = {
        sign = false,
        width = "full",
        left_pad = 2,
        border = "thin",
      },
      checkbox = { enabled = false },
      bullet = { icons = { "•", "◦", "▪", "▫" } },
      -- keep wrapped list items and quotes aligned with their text
      win_options = {
        concealcursor = { rendered = "nvc" },
        breakindent = { default = false, rendered = true },
        breakindentopt = { default = "", rendered = "list:-1" },
        linebreak = { default = false, rendered = true },
      },
    },
    config = function(_, opts)
      require("render-markdown").setup(opts)
      Snacks.toggle({
        name = "Render Markdown",
        get = require("render-markdown").get,
        set = require("render-markdown").set,
      }):map("<leader>um")
    end,
  },
}
