local parsers = {
  "c", "cpp", "go", "rust", "lua", "luadoc", "luap", "python", "bash",
  "html", "javascript", "typescript", "tsx", "vim", "vimdoc", "comment",
  "query", "regex", "diff", "json", "markdown", "markdown_inline", "toml", "yaml",
}

local max_highlight_bytes = 1024 * 1024

local function attach(buf, lang)
  local bytes = vim.api.nvim_buf_get_offset(buf, vim.api.nvim_buf_line_count(buf))
  if bytes > max_highlight_bytes then
    vim.treesitter.stop(buf)
  elseif vim.treesitter.query.get(lang, "highlights") then
    vim.treesitter.start(buf, lang)
  end
  if vim.treesitter.query.get(lang, "indents") then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end

  local function map(mode, key, fn, desc)
    vim.keymap.set(mode, key, fn, { buffer = buf, desc = desc })
  end

  map("n", "gnn", function() vim.treesitter.select("parent") end, "Select syntax node")
  map("x", "grn", function() vim.treesitter.select("parent") end, "Expand to parent node")
  map("x", "grm", function() vim.treesitter.select("child") end, "Shrink to child node")

  local select = require("nvim-treesitter-textobjects.select").select_textobject
  map("x", "grc", function() select("@local.scope", "locals") end, "Select enclosing scope")
  if not vim.treesitter.query.get(lang, "textobjects") then return end

  local move = require("nvim-treesitter-textobjects.move")
  local swap = require("nvim-treesitter-textobjects.swap")
  local objects = { k = "block", c = "class", ["?"] = "conditional", f = "function", l = "loop", a = "parameter" }
  for key, name in pairs(objects) do
    local outer, inner = "@" .. name .. ".outer", "@" .. name .. ".inner"
    map({ "x", "o" }, "a" .. key, function() select(outer, "textobjects") end, "Around " .. name)
    map({ "x", "o" }, "i" .. key, function() select(inner, "textobjects") end, "Inside " .. name)
  end
  for _, key in ipairs({ "k", "f", "a" }) do
    local name = objects[key]
    local query = "@" .. name .. (key == "a" and ".inner" or ".outer")
    local modes = { "n", "x", "o" }
    map(modes, "]" .. key, function() move.goto_next_start(query) end, "Next " .. name .. " start")
    map(modes, "]" .. key:upper(), function() move.goto_next_end(query) end, "Next " .. name .. " end")
    map(modes, "[" .. key, function() move.goto_previous_start(query) end, "Previous " .. name .. " start")
    map(modes, "[" .. key:upper(), function() move.goto_previous_end(query) end, "Previous " .. name .. " end")
    map("n", ">" .. key, function() swap.swap_next(query) end, "Swap next " .. name)
    map("n", "<" .. key, function() swap.swap_previous(query) end, "Swap previous " .. name)
  end
end

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    dependencies = {
      {
        "nvim-treesitter/nvim-treesitter-textobjects",
        branch = "main",
        opts = {
          select = { lookahead = true },
          move = { set_jumps = true },
        },
      },
      { "JoosepAlviste/nvim-ts-context-commentstring" },
    },
    config = function()
      local ts = require("nvim-treesitter")
      local can_install = vim.fn.executable("tree-sitter") == 1
      if can_install then ts.install(parsers) end

      vim.api.nvim_create_autocmd("FileType", {
        callback = function(event)
          local buf = event.buf
          local lang = vim.treesitter.language.get_lang(event.match)
          if not lang then return end
          if vim.treesitter.language.add(lang) then
            attach(buf, lang)
          elseif can_install and require("nvim-treesitter.parsers")[lang] then
            ts.install(lang):await(vim.schedule_wrap(function(err, ok)
              if err or not ok or not vim.api.nvim_buf_is_loaded(buf) then return end
              if vim.bo[buf].filetype == event.match and vim.treesitter.language.add(lang) then attach(buf, lang) end
            end))
          end
        end,
      })
    end,
  },

  -- Automatically add closing tags for HTML and JSX
  {
    "windwp/nvim-ts-autotag",
    opts = {},
  },
}
