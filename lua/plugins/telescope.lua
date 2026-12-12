local function find_git_root()
  local file = vim.api.nvim_buf_get_name(0)
  local cwd = vim.fn.getcwd()
  local dir = file == "" and cwd or vim.fs.dirname(file)
  local root = vim.fn.systemlist({ "git", "-C", dir, "rev-parse", "--show-toplevel" })
  return vim.v.shell_error == 0 and root[1] or cwd
end

return {
  {
    "nvim-telescope/telescope.nvim",
    branch = "0.1.x",
    lazy = false,
    dependencies = {
      "nvim-lua/plenary.nvim",
      {
        "nvim-telescope/telescope-fzf-native.nvim",
        build = "make",
        cond = function() return vim.fn.executable("make") == 1 end,
      },
    },
    opts = {
      defaults = { path_display = { "smart" } },
    },
    config = function(_, opts)
      local telescope = require("telescope")
      telescope.setup(opts)

      -- Enable telescope fzf native, if installed
      pcall(telescope.load_extension, "fzf")

      local builtin = require("telescope.builtin")

      local function nmap(lhs, rhs, desc) vim.keymap.set("n", lhs, rhs, { desc = desc }) end

      -- Git
      nmap("<leader>Gb", function() builtin.git_branches({ use_file_path = true }) end, "Git branches")
      nmap("<leader>gC", function() builtin.git_commits({ use_file_path = true }) end, "Git commits (repository)")
      nmap("<leader>GC", function() builtin.git_bcommits({ use_file_path = true }) end, "Git commits (current file)")
      nmap("<leader>gt", function() builtin.git_status({ use_file_path = true }) end, "Git status")

      nmap("<leader>f<cr>", builtin.resume, "Resume previous search")
      nmap("<C-p>", function() builtin.find_files({ search_dirs = { find_git_root() } }) end, "Find files")
      nmap("<leader>ff", function() builtin.find_files({ search_dirs = { find_git_root() } }) end, "Find files")
      nmap("<leader>f/", builtin.current_buffer_fuzzy_find, "Find words in current buffer")
      nmap("<leader><space>", builtin.buffers, "Find buffers")
      nmap("<leader>fb", builtin.buffers, "Find buffers")
      nmap("<leader>fw", builtin.grep_string, "Find word under cursor")
      nmap("<leader>fs", function() builtin.live_grep({ search_dirs = { find_git_root() } }) end, "Find by grep")
      nmap(
        "<leader>fF",
        function() builtin.find_files({ search_dirs = { find_git_root() }, hidden = true, no_ignore = true }) end,
        "Find all files"
      )
      nmap(
        "<leader>fS",
        function()
          builtin.live_grep({ search_dirs = { find_git_root() }, additional_args = { "--hidden", "--no-ignore" } })
        end,
        "Find by grep all files"
      )
      nmap("<leader>f'", builtin.marks, "Find marks")
      nmap("<leader>fh", builtin.help_tags, "Find help")
      nmap("<leader>ft", builtin.builtin, "Find telescope commands")
      nmap("<leader>fC", builtin.commands, "Find commands")
      nmap("<leader>fk", builtin.keymaps, "Find keymaps")
      nmap("<leader>fm", builtin.man_pages, "Find man")
      nmap("<leader>f?", builtin.oldfiles, "Find recently opened files")
      nmap("<leader>fo", builtin.oldfiles, "Find recently opened files")
      nmap("<leader>fR", builtin.registers, "Find registers")
    end,
  },
}
