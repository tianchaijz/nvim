return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    plugins = { spelling = true },
    disable = { ft = { "TelescopePrompt" } },
    spec = {
      mode = { "n", "v" },
      { "g", group = "goto" },
      { "]", group = "next" },
      { "[", group = "prev" },
      { "<leader>a", group = "aerial" },
      { "<leader>b", group = "buffer" },
      { "<leader>c", group = "cursor/copy" },
      { "<leader>e", group = "explorer" },
      { "<leader>g", group = "git" },
      { "<leader>h", group = "highlight" },
      { "<leader>f", group = "find" },
      { "<leader>w", group = "windows" },
    },
  },
}
