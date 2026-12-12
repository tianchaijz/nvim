local selection = require("editor.selection")

local M = {}

local function paste_to_pane()
  if not vim.env.TMUX_PANE then
    vim.notify("Open Neovim in tmux to send text to pane 0", vim.log.levels.ERROR)
    return
  end
  local pane = vim.fn.systemlist({
    "tmux", "display-message", "-p", "-t", vim.env.TMUX_PANE, "#{window_id}.#{pane_index}",
  })
  if vim.v.shell_error ~= 0 then
    vim.notify(table.concat(pane, "\n"), vim.log.levels.ERROR)
    return
  end
  local window, index = (pane[1] or ""):match("^(@%d+)%.(%d+)$")
  if not window or index == "0" then
    vim.notify("Cannot send to tmux pane 0 from this pane", vim.log.levels.ERROR)
    return
  end
  local buffer = "nvim-" .. vim.fn.getpid()
  local result = vim.fn.system({ "tmux", "load-buffer", "-b", buffer, "-" }, selection.text())
  if vim.v.shell_error ~= 0 then
    vim.notify(result, vim.log.levels.ERROR)
    return
  end
  result = vim.fn.system({ "tmux", "paste-buffer", "-d", "-b", buffer, "-t", window .. ".0" })
  if vim.v.shell_error ~= 0 then
    vim.fn.system({ "tmux", "delete-buffer", "-b", buffer })
    vim.notify(result, vim.log.levels.ERROR)
  end
end

function M.send()
  paste_to_pane()
  selection.leave()
end

return M
