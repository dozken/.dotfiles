return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        biome = {
          -- the default list also has markdown, html and yaml, which starts a
          -- whole-project scan just to read a doc
          filetypes = {
            "astro",
            "css",
            "graphql",
            "javascript",
            "javascriptreact",
            "json",
            "jsonc",
            "scss",
            "svelte",
            "typescript",
            "typescriptreact",
            "vue",
          },
        },
      },
    },
  },
}
