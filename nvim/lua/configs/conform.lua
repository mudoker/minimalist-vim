local options = {
  formatters_by_ft = {
    lua = { "stylua" },
    c = { "clang-format" },
    cpp = { "clang-format" },
    arduino = { "clang-format" },
    go = { "goimports", "gofmt" },
    javascript = { "biome", lsp_format = "fallback" },
    typescript = { "biome", lsp_format = "fallback" },
    javascriptreact = { "biome", lsp_format = "fallback" },
    typescriptreact = { "biome", lsp_format = "fallback" },
    json = { "biome", lsp_format = "fallback" },
    rust = { "rustfmt", lsp_format = "fallback" },
    toml = { "taplo", lsp_format = "fallback" },
  },

  format_on_save = {
    timeout_ms = 500,
    lsp_format = "fallback",
  },
}

return options
