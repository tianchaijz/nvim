local M = {}
local marks_by_buffer = {}

local function mark_at(buf, line)
  if not marks_by_buffer[buf] then
    -- Share one snapshot across the lines rendered in this event-loop turn.
    local by_line = {}
    local marks = vim.fn.getmarklist(buf)
    vim.list_extend(marks, vim.fn.getmarklist())
    for _, mark in ipairs(marks) do
      local row = mark.pos[2]
      if mark.pos[1] == buf and not by_line[row] and mark.mark:match("^'[a-zA-Z]$") then
        by_line[row] = { text = mark.mark:sub(2), hl = "DiagnosticHint" }
      end
    end
    marks_by_buffer[buf] = by_line
    vim.schedule(function() marks_by_buffer[buf] = nil end)
  end
  return marks_by_buffer[buf][line]
end

local function signs_at(buf, line)
  local left, right
  local signs = vim.api.nvim_buf_get_extmarks(buf, -1, { line - 1, 0 }, { line - 1, -1 }, {
    details = true,
    type = "sign",
  })
  for _, extmark in ipairs(signs) do
    local sign = extmark[4]
    if (sign.sign_hl_group or ""):find("GitSign") then
      if not right or sign.priority >= right.priority then right = sign end
    elseif not left or sign.priority >= left.priority then
      left = sign
    end
  end
  return left, right
end

local function icon(text, hl)
  if not text then return "  " end
  text = text:gsub("%%", "%%%%")
  return hl and ("%#" .. hl .. "#" .. text .. "%*") or text
end

local function line_number(win)
  if vim.v.virtnum ~= 0 then return "" end
  if vim.wo[win].relativenumber and (vim.v.relnum ~= 0 or not vim.wo[win].number) then return "%=%r " end
  return vim.wo[win].number and "%=%l " or ""
end

function M.render()
  local win = vim.g.statusline_winid
  local number = line_number(win)
  if vim.wo[win].signcolumn == "no" then return number end

  local buf = vim.api.nvim_win_get_buf(win)
  local line = vim.v.lnum
  local sign, git = signs_at(buf, line)
  local mark = mark_at(buf, line)
  local left = "  "
  if mark then
    left = icon(mark.text .. " ", mark.hl)
  elseif sign and vim.v.virtnum == 0 then
    left = icon(sign.sign_text, sign.sign_hl_group)
  end

  if vim.bo[buf].buftype ~= "" then return left .. number end
  local closed = vim.api.nvim_win_call(win, function() return vim.fn.foldclosed(line) >= 0 end)
  local right = "  "
  if closed then
    right = icon((vim.opt.fillchars:get().foldclose or "") .. " ", "Folded")
  elseif git then
    right = icon(git.sign_text, git.sign_hl_group)
  end
  return left .. number .. right
end

return M
