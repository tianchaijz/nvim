return {
  "nvim-tree/nvim-tree.lua",
  version = "*",
  lazy = false,
  dependencies = {
    "nvim-tree/nvim-web-devicons",
  },
  opts = {},
  config = function(_, opts)
    require("nvim-tree").setup(opts)
    local tree = require("nvim-tree.api").tree
    vim.keymap.set("n", "<leader>ee", "<cmd>NvimTreeToggle<cr>", { desc = "NvimTree explorer" })
    vim.keymap.set("n", "<leader>er", tree.change_root_to_node, { desc = "Explorer: change root to node" })
    vim.keymap.set("n", "<leader>ep", tree.change_root_to_parent, { desc = "Explorer: change root to parent" })
  end,
}
