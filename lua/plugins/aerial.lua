return {
  {
    "stevearc/aerial.nvim",
    opts = {
      backends = { "treesitter", "markdown", "man" },
      layout = {
        min_width = 30,
        max_width = { 50, 0.25 },
        default_direction = "prefer_left",
      },
    },
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
    },
    config = function(_, opts)
      require("aerial").setup(opts)
      vim.keymap.set("n", "<leader>aa", "<cmd>AerialToggle<cr>", { desc = "Aerial code outline window" })
    end,
  },
}
