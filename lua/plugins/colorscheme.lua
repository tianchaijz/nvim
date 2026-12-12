return {
  "navarasu/onedark.nvim",
  priority = 1000,
  opts = {
    style = "darker",
    transparent = true,
    highlights = {
      ColorColumn = { fg = "$black", bg = "#ffb928" },
      CursorColumn = { fg = "$black", bg = "#ffb928" },
      Visual = { fg = "$bg0", bg = "$yellow" },
    },
  },
  config = function(_, opts)
    require("onedark").setup(opts)
    require("onedark").load()
  end,
}
