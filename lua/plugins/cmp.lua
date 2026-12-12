return {
  "hrsh7th/nvim-cmp",
  dependencies = {
    "hrsh7th/cmp-buffer",
    "hrsh7th/cmp-path",
    "windwp/nvim-autopairs",
    { "saadparwaiz1/cmp_luasnip", dependencies = { "L3MON4D3/LuaSnip" } },
    "rafamadriz/friendly-snippets",
  },
  event = "InsertEnter",
  opts = function()
    local cmp = require("cmp")
    local luasnip = require("luasnip")

    local function has_words_before()
      local line, col = unpack(vim.api.nvim_win_get_cursor(0))
      return col ~= 0 and vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]:sub(col, col):match("%s") == nil
    end

    local function cmp_tab(fallback)
      if cmp.visible() then
        cmp.select_next_item({ behavior = cmp.SelectBehavior.Insert })
        return
      end

      if luasnip.expand_or_jumpable() then
        luasnip.expand_or_jump()
        return
      end

      if has_words_before() then
        cmp.complete()
        return
      end

      fallback()
    end

    local function cmp_stab(fallback)
      if cmp.visible() then
        cmp.select_prev_item()
        return
      end

      if luasnip.jumpable(-1) then
        luasnip.jump(-1)
        return
      end

      fallback()
    end

    local function cmp_cr(fallback)
      if cmp.visible() and cmp.confirm({ select = false, behavior = cmp.ConfirmBehavior.Insert }) then return end
      fallback()
    end

    local border_opts = {
      border = "rounded",
      winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,CursorLine:PmenuSel,Search:None",
    }

    return {
      preselect = cmp.PreselectMode.None,
      completion = {
        completeopt = "menu,menuone,noinsert,noselect",
        keyword_length = 1,
      },
      formatting = {
        fields = { "kind", "abbr", "menu" },
        format = function(entry, item)
          item.menu = ({
            luasnip = "[S]",
            buffer = "[B]",
            path = "[P]",
          })[entry.source.name]
          item.abbr = vim.fn.strcharpart(item.abbr, 0, 32)
          return item
        end,
      },
      window = {
        completion = cmp.config.window.bordered(border_opts),
        documentation = cmp.config.window.bordered(border_opts),
      },
      snippet = {
        expand = function(args) luasnip.lsp_expand(args.body) end,
      },
      sources = cmp.config.sources({
        { name = "buffer" },
        { name = "luasnip" },
        { name = "path" },
      }),
      mapping = cmp.mapping.preset.insert({
        ["<C-c>"] = cmp.mapping({ i = cmp.mapping.abort(), c = cmp.mapping.close() }),
        ["<C-n>"] = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Insert }),
        ["<C-p>"] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Insert }),
        ["<C-u>"] = cmp.mapping(cmp.mapping.scroll_docs(-4), { "i", "c" }),
        ["<C-d>"] = cmp.mapping(cmp.mapping.scroll_docs(4), { "i", "c" }),
        ["<C-y>"] = cmp.mapping({
          i = cmp.mapping.confirm({ behavior = cmp.ConfirmBehavior.Insert, select = true }),
          c = function(fallback)
            if cmp.visible() then
              cmp.confirm({ behavior = cmp.ConfirmBehavior.Insert, select = true })
            else
              fallback()
            end
          end,
        }),
        ["<CR>"] = cmp.mapping(cmp_cr),
        ["<Tab>"] = cmp.mapping(cmp_tab, { "i", "s" }),
        ["<S-Tab>"] = cmp.mapping(cmp_stab, { "i", "s" }),
      }),
    }
  end,
  config = function(_, opts)
    local cmp = require("cmp")
    require("luasnip.loaders.from_vscode").lazy_load()

    cmp.setup(opts)
    local autopairs = require("nvim-autopairs.completion.cmp")
    cmp.event:on("confirm_done", autopairs.on_confirm_done({ tex = false }))
  end,
}
