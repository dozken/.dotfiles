return {
  {
    "laytan/cloak.nvim",
    event = { "BufReadPre .env*,*.env", "BufNewFile .env*,*.env" },
    opts = {
      cloak_character = "*",
      highlight_group = "Comment",
      try_all_patterns = true,
      patterns = {
        {
          file_pattern = { ".env*", "*.env" },
          cloak_pattern = "=.+",
        },
      },
    },
  },
}
