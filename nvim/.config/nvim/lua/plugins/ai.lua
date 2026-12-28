-- Needs opencode v2+. It connects to any opencode running in the same project,
-- edited files reload, and each turn's edits land in quickfix (]q / [q).
local function toggle()
  Snacks.terminal.toggle("opencode", { win = { position = "right" } })
end

local function mention_file()
  local path = vim.api.nvim_buf_get_name(0)
  if path ~= "" then
    require("opencode").mention(path)
  end
end

return {
  {
    "nickjvandyke/opencode.nvim",
    event = "VeryLazy",
    keys = {
      { "<leader>aa", mention_file, desc = "Mention file to opencode" },
      { "<leader>at", toggle, desc = "Toggle opencode" },
      {
        "<leader>ao",
        function()
          return require("opencode").operator()
        end,
        mode = { "n", "x" },
        desc = "Mention range to opencode",
        expr = true,
      },
      {
        "<leader>aO",
        function()
          return require("opencode").operator() .. "_"
        end,
        desc = "Mention line to opencode",
        expr = true,
      },
    },
  },
  {
    "folke/which-key.nvim",
    opts = { spec = { { "<leader>a", group = "ai", icon = " " } } },
  },
}
