return {
  "tpope/vim-fugitive",
  "tpope/vim-rhubarb",

  "sindrets/diffview.nvim",

  {
    "lewis6991/gitsigns.nvim",
    lazy = false,
    keys = { { "<leader>ga", "<cmd>Gitsigns stage_buffer<cr>", desc = "Git add file" } },
    opts = {
      signs = {
        add = { text = "+" },
        change = { text = "~" },
        delete = { text = "_" },
        topdelete = { text = "‾" },
        changedelete = { text = "~" },
      },
      current_line_blame = false, -- Toggle with `:Gitsigns toggle_current_line_blame`
      on_attach = function(bufnr)
        local function buf_nmap(lhs, rhs, opts)
          opts.buffer = bufnr
          vim.keymap.set("n", lhs, rhs, opts)
        end

        local gs = require("gitsigns")

        buf_nmap("]c", function()
          if vim.wo.diff then return "]c" end
          vim.schedule(function() gs.next_hunk() end)
          return "<Ignore>"
        end, { expr = true, desc = "Jump to next git hunk" })

        buf_nmap("[c", function()
          if vim.wo.diff then return "[c" end
          vim.schedule(function() gs.prev_hunk() end)
          return "<Ignore>"
        end, { expr = true, desc = "Jump to previous git hunk" })

        buf_nmap("<leader>gb", function() gs.blame_line() end, { desc = "View git blame" })
        buf_nmap("<leader>gB", function() gs.blame_line({ full = true }) end, { desc = "View full git blame" })

        buf_nmap("<leader>gp", gs.preview_hunk, { desc = "Preview git hunk" })
        buf_nmap("<leader>gr", gs.reset_hunk, { desc = "Reset git hunk" })
        buf_nmap("<leader>gR", gs.reset_buffer, { desc = "Reset git buffer" })
        buf_nmap("<leader>gs", gs.stage_hunk, { desc = "Stage git hunk" })
        buf_nmap("<leader>gS", gs.stage_buffer, { desc = "Stage git buffer" })
        buf_nmap("<leader>gu", gs.undo_stage_hunk, { desc = "Unstage git hunk" })
        buf_nmap("<leader>gd", gs.diffthis, { desc = "View git diff" })
        buf_nmap("<leader>gD", function() gs.diffthis("~") end, { desc = "Git diff against last commit" })
      end,
    },
  },

  {
    "NeogitOrg/neogit",
    lazy = false,
    config = true,
    keys = {
      { "<leader>gn", "<cmd>Neogit<cr>" },
      { "<leader>gc", "<cmd>Neogit commit<cr>", desc = "Git commit" },
    },
  },

  {
    "kdheepak/lazygit.nvim",
    lazy = false,
  },
}
