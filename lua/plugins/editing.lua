return {
  {
    "kylechui/nvim-surround",
    opts = {},
  },

  {
    "numToStr/Comment.nvim",
    opts = {},
    lazy = false,
    config = function(_, opts)
      require("Comment").setup(opts)
      vim.keymap.set("n", "<leader>/", "<Plug>(comment_toggle_linewise_current)", { desc = "Toggle comment line" })
      vim.keymap.set(
        "x", "<leader>/", "<Plug>(comment_toggle_linewise_visual)", { desc = "Toggle comment for selection" }
      )
    end,
  },

  {
    "Mr-LLLLL/interestingwords.nvim",
    lazy = false,
    opts = {
      -- colors = { "#aeee00", "#ff0000", "#0000ff", "#b88823", "#ffa724", "#ff2c4b" },
      colors = { "#8CCBEA", "#A4E57E", "#FFDB72", "#FF7272", "#FFB3FF", "#9999FF" },
      search_count = false,
      navigation = true,
      search_key = "<leader>m",
      cancel_search_key = "<leader>M",
      color_key = "<leader>k",
      cancel_color_key = "<leader>K",
    },
  },

  { "folke/todo-comments.nvim", opts = {} },
}
