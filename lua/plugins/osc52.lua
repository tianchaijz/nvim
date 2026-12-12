-- https://gist.github.com/yudai/95b20e3da66df1b066531997f982b57b
-- https://github.com/mobile-shell/mosh/pull/1054

--[[
mosh: 1.4.0
tmux: 3.3a
  set -g set-clipboard on
  set -g allow-passthrough on
  set -ag terminal-overrides ",xterm-256color:Ms=\\E]52;c;%p2%s\\7"
kitty:
  clipboard_control write-clipboard write-primary read-clipboard-ask read-primary-ask
--]]

return {
  "ojroques/nvim-osc52",
  opts = {
    max_length = 0, -- Maximum length of selection (0 for no limit)
    silent = false, -- Disable message on successful copy
    trim = false, -- Trim surrounding whitespaces before copy
    tmux_passthrough = true, -- Use tmux passthrough (requires tmux: set -g allow-passthrough on)
  },

  config = function(_, opts)
    local osc52 = require("osc52")
    osc52.setup(opts)
    vim.keymap.set("v", "<leader>cy", osc52.copy_visual, { desc = "Copy to system clipboard" })
    vim.keymap.set("n", "<leader>cy", osc52.copy_operator, { expr = true, desc = "Copy to system clipboard" })
    vim.keymap.set(
      "n",
      "<leader>cr",
      function() osc52.copy_register('"') end,
      { desc = "Copy default register to system clipboard" }
    )
  end,
}
