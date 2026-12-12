return {
  "smoka7/hop.nvim",
  lazy = false,
  opts = {
    keys = "asdfqwer;lkjpoiuxcv,mnhytgb",
    case_insensitive = true,
    char2_fallback_key = "<CR>",
    quit_key = "<Esc>",
  },

  config = function(_, opts)
    local hop = require("hop")
    hop.setup(opts)

    vim.keymap.set("n", ",s", "<cmd>HopChar1<cr>", { desc = "Hop to character" })
    vim.keymap.set("n", ",j", "<cmd>HopWord<cr>", { desc = "Hop to word" })
  end,
}
