local selection = require("editor.selection")

local M = {}

local paste_file = "/tmp/nvim-shared-paste.txt"

function M.write()
  local text = selection.text()
  local fd = assert(vim.uv.fs_open(paste_file, "w", tonumber("600", 8)))
  local written, err = vim.uv.fs_write(fd, text, 0)
  assert(vim.uv.fs_close(fd))
  assert(written == #text, err or "Incomplete write to " .. paste_file)

  selection.leave()
  vim.notify("Copied to " .. paste_file)
end

function M.paste()
  local fd = io.open(paste_file, "r")
  if not fd then return end
  local data = fd:read("*a")
  fd:close()

  if data == "" then return end
  local lines = vim.split(data, "\n", { plain = true })
  if #lines == 1 then
    vim.api.nvim_put(lines, "c", true, false)
    return
  end
  if lines[#lines] == "" then table.remove(lines) end
  vim.api.nvim_put(lines, "l", true, false)
end

return M
