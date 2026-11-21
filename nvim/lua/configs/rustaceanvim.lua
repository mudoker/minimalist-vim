local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
local codelldb_path = mason_bin .. "/codelldb"
local liblldb_path = vim.fn.stdpath("data") .. "/mason/packages/codelldb/extension/lldb/lib/liblldb.so"

vim.g.rustaceanvim = function()
  local dap_adapter = nil
  if vim.uv.fs_stat(codelldb_path) and vim.uv.fs_stat(liblldb_path) then
    local cfg_ok, cfg = pcall(require, "rustaceanvim.config")
    if cfg_ok then
      dap_adapter = cfg.get_codelldb_adapter(codelldb_path, liblldb_path)
    end
  end

  local nvc_lsp = require("nvchad.configs.lspconfig")
  local capabilities = vim.deepcopy(nvc_lsp.capabilities)
  local cmp_lsp_ok, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
  if cmp_lsp_ok then
    capabilities = cmp_nvim_lsp.default_capabilities(capabilities)
  end

  -- Detect if the current Rust buffer belongs to a WASM project (e.g. wasm-bindgen)
  local bufname = vim.api.nvim_buf_get_name(0)
  local is_wasm = false
  if bufname ~= "" then
    local cargo_toml = vim.fn.findfile("Cargo.toml", vim.fs.dirname(bufname) .. ";")
    if cargo_toml ~= "" then
      local f = io.open(cargo_toml, "r")
      if f then
        local content = f:read("*a")
        f:close()
        if content:find("wasm%-bindgen") or content:find("wasm%-pack") or content:find("wasm32") then
          is_wasm = true
        end
      end
    end
  end

  return {
    tools = {
      float_win_config = {
        border = "rounded",
      },
    },
    server = {
      capabilities = capabilities,
      on_attach = function(client, bufnr)
        if nvc_lsp.on_attach then
          nvc_lsp.on_attach(client, bufnr)
        end

        if vim.lsp.inlay_hint then
          pcall(vim.lsp.inlay_hint.enable, true, { bufnr = bufnr })
        end
      end,
      default_settings = {
        ["rust-analyzer"] = {
          completion = {
            autoimport = {
              enable = true,
            },
            postfix = {
              enable = true,
            },
            callable = {
              snippets = "fill_arguments",
            },
          },
          cargo = {
            allFeatures = true,
            loadOutDirsFromCheck = true,
            buildScripts = {
              enable = true,
            },
            target = is_wasm and "wasm32-unknown-unknown" or nil,
          },
          checkOnSave = true,
          check = {
            command = "clippy",
            targets = is_wasm and "wasm32-unknown-unknown" or nil,
          },
          procMacro = {
            enable = true,
            ignored = {
              ["async-trait"] = { "async_trait" },
              ["napi-derive"] = { "napi" },
              ["async-recursion"] = { "async_recursion" },
            },
          },
          inlayHints = {
            bindingModeHints = { enable = false },
            chainingHints = { enable = true },
            closingBraceHints = { enable = true, minLines = 25 },
            closureReturnTypeHints = { enable = "never" },
            lifetimeElisionHints = { enable = "never" },
            parameterHints = { enable = true },
            typeHints = {
              enable = true,
              hideClosureInitialization = false,
              hideNamedConstructor = false,
            },
          },
          diagnostics = {
            enable = true,
          },
        },
      },
    },
    dap = dap_adapter and { adapter = dap_adapter } or nil,
  }
end
