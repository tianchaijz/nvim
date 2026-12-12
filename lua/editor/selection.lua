local M = {}

local function paragraph_text()
  local cursor_row = vim.api.nvim_win_get_cursor(0)[1]
  local start_row, end_row = cursor_row, cursor_row

  while start_row > 0 do
    local line = vim.api.nvim_buf_get_lines(0, start_row - 1, start_row, true)[1]
    if line == "" then break end
    start_row = start_row - 1
  end

  local num_rows = vim.api.nvim_buf_line_count(0)
  while end_row < num_rows do
    local line = vim.api.nvim_buf_get_lines(0, end_row, end_row + 1, true)[1]
    if line == "" then break end
    end_row = end_row + 1
  end

  local lines = vim.api.nvim_buf_get_lines(0, start_row, end_row, true)

  return table.concat(lines, "\n") .. "\n"
end

function M.text()
  local mode = vim.fn.mode()
  if mode == "n" then return paragraph_text() end

  local first, last = vim.fn.getpos("v"), vim.fn.getpos(".")
  local opts = { type = mode }
  local lines = vim.fn.getregion(first, last, opts)
  local text = table.concat(lines, "\n")
  if mode == "V" then return text .. "\n" end
  if mode ~= "v" then return text end

  if first[2] > last[2] or (first[2] == last[2] and first[3] > last[3]) then first, last = last, first end
  -- An exclusive selection ending at column one includes the preceding newline.
  if #lines < last[2] - first[2] + 1 then return text .. "\n" end
  -- The line break is one column past the final character.
  if last[2] < vim.fn.line("$") and last[3] > #vim.fn.getline(last[2]) then
    if vim.o.selection == "inclusive" or (vim.o.selection == "exclusive" and vim.deep_equal(first, last)) then
      return text .. "\n"
    end
  end
  return text
end

function M.leave()
  if vim.fn.mode() == "n" then return end
  vim.cmd.normal({ vim.keycode("<Esc>"), bang = true })
end

return M
