return {
  "stevearc/conform.nvim",
  opts = {
    formatters_by_ft = {
      go = { "goimports", "gofmt" },
      rust = { "rustfmt" },
      lua = { "stylua" },
      c = { "clang-format" },
      cpp = { "clang-format" },
      cmake = { "cmake_format" },
      sh = { "shfmt", "shellcheck" },
      toml = { "taplo" },
      ["*"] = { "codespell" },
      ["_"] = { "trim_whitespace" },
    },
    formatters = {
      stylua = { require_cwd = true },
    },
    format_on_save = { timeout_ms = 3000 },
  },
}
