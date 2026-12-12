local map = vim.keymap.set
local function nmap(lhs, rhs, opts) map("n", lhs, rhs, opts) end

map({ "n", "v" }, "<leader>", "<Nop>")

-- Save key strokes (now we do not need to press shift to enter command mode).
map({ "n", "x" }, ";", ":")
map({ "n", "i", "v" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save file" })

nmap("<leader><cr>", "<cmd>noh<cr>", { desc = "Disable search highlight" })

nmap("<esc>", "<cmd>nohlsearch<cr>")

-- :help g
map("x", "$", "g_")
map("x", "o", "<Esc>'>o", { desc = "Open a line below the selection" })
nmap("G", "Gzz")
map("v", "G", "G$")

-- Better up/down
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true })

-- Navigate windows
nmap("<C-h>", "<C-w>h", { desc = "Goto left window" })
nmap("<C-j>", "<C-w>j", { desc = "Goto lower window" })
nmap("<C-k>", "<C-w>k", { desc = "Goto upper window" })
nmap("<C-l>", "<C-w>l", { desc = "Goto right window" })

-- Resize window
nmap("<A-h>", "<cmd>resize +2<cr>", { desc = "Increase window height" })
nmap("<A-H>", "<cmd>resize -2<cr>", { desc = "Decrease window height" })
nmap("<A-w>", "<cmd>vertical resize +2<cr>", { desc = "Increase window width" })
nmap("<A-W>", "<cmd>vertical resize -2<cr>", { desc = "Decrease window width" })

-- Split window
nmap("<leader>-", "<C-w>s", { desc = "Split window below" })
nmap("<leader>|", "<C-w>v", { desc = "Split window right" })
nmap("<leader>w-", "<C-w>s", { desc = "Split window below" })
nmap("<leader>w|", "<C-w>v", { desc = "Split window right" })
nmap("<leader>ww", "<C-w>p", { desc = "Goto other window" })
nmap("<leader>wd", "<C-w>c", { desc = "Delete window" })

-- Buffers
nmap("<S-h>", "<cmd>bprevious<cr>", { desc = "Prev buffer" })
nmap("<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })
nmap("[b", "<cmd>bprevious<cr>", { desc = "Prev buffer" })
nmap("]b", "<cmd>bnext<cr>", { desc = "Next buffer" })
nmap("<leader>bb", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })

-- Navigate tabs
nmap("]t", vim.cmd.tabnext, { desc = "Next tab" })
nmap("[t", vim.cmd.tabprevious, { desc = "Previous tab" })

map("x", "ss", function()
  local mode = vim.fn.mode()
  local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
  if mode == vim.keycode("<C-v>") and #lines > 1 then
    vim.notify("Select contiguous text to substitute", vim.log.levels.WARN)
    return "<Esc>"
  end

  -- Assume plain text. getregion() represents embedded NUL bytes as newlines,
  -- so a selection containing NUL could match across lines after this join.
  local text = table.concat(lines, "\n")
  if not text:find("[^\n]") then return "<Esc>" end

  local pattern = vim.fn.escape(text, "\\/"):gsub("\n", "\\n")
  -- Keep control bytes and strings like <CR> literal in the returned keys.
  pattern = pattern:gsub("%c", function(c) return ("\\%%x%02x"):format(c:byte()) end):gsub("<", "<lt>")
  return "<Esc>:%s/\\V\\C" .. pattern .. "//g<Left><Left>"
end, { expr = true, desc = "Replace selected text literally" })

-- Preserve the last yank when deleting a single blank line.
-- [src: https://www.reddit.com/r/neovim/comments/w0jzzv/comment/igfjx5y/]
local function smart_dd()
  if vim.v.count1 == 1 and vim.v.register == '"' and vim.api.nvim_get_current_line():match("^%s*$") then
    return '"_dd'
  end
  return "dd"
end
map("n", "dd", smart_dd, { expr = true, desc = "Smart deletion" })

-- With this you can use > < multiple time for changing indent when you visual selected text.
map("v", "<", "<gv", { desc = "Shift lines" })
map("v", ">", ">gv", { desc = "Shift lines" })

-- https://github.com/sei40kr/nvimacs/blob/main/plugin/nvimacs.lua
map("!", "<C-a>", "<Home>", { desc = "Begin" })
map("i", "<C-e>", "<End>", { desc = "End" })
map("!", "<C-b>", "<Left>", { desc = "Left" })
map("!", "<C-f>", "<Right>", { desc = "Right" })

-- Kill line
map("i", "<C-k>", function()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local line = vim.api.nvim_get_current_line()
  if line ~= "" then
    line = line:sub(0, col)
    vim.api.nvim_buf_set_lines(0, row - 1, row, false, { line })
  end
end, { desc = "Kill line" })
map("c", "<C-k>", "<C-f>d$<C-c><End>")

local function set_cc()
  local win = vim.api.nvim_get_current_win()
  local pos = vim.api.nvim_win_get_cursor(0)

  local col = tostring(pos[2] + 1)
  local cc = vim.api.nvim_get_option_value("colorcolumn", { win = win })
  local arr = cc == "" and {} or vim.split(cc, ",")

  if vim.tbl_contains(arr, col) then
    arr = vim.tbl_filter(function(v) return v ~= col end, arr)
  else
    table.insert(arr, col)
  end

  vim.api.nvim_win_set_option(win, "colorcolumn", table.concat(arr, ","))
end

-- vim.cmd([[highlight ColorColumn guibg=Green]])
nmap("<leader>hc", set_cc, { desc = "Hlighlight current column" })
nmap("<leader>cl", function() vim.opt.cursorcolumn = not vim.opt.cursorcolumn end, { desc = "Togle cursor column" })

local shared_paste = require("editor.shared_paste")
map({ "n", "x" }, ",tee", shared_paste.write, { desc = "Tee" })
nmap(",cat", shared_paste.paste, { desc = "Cat" })
map({ "n", "x" }, "<C-c><C-c>", require("editor.tmux").send, { desc = "Send selected text to tmux pane" })
