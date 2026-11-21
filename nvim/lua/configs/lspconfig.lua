-- Prepend Mason's bin directory to the PATH so that Neovim can find the LSP executables immediately
local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
vim.env.PATH = mason_bin .. ":" .. vim.env.PATH

local nvc_lsp = require("nvchad.configs.lspconfig")

-- Enhance NvChad capabilities with cmp_nvim_lsp for auto-imports, resolve commands, and snippets
local cmp_lsp_ok, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
if cmp_lsp_ok then
  nvc_lsp.capabilities = cmp_nvim_lsp.default_capabilities(nvc_lsp.capabilities)
end

-- Initialize NvChad defaults (base46 LSP highlights, diagnostics, LspAttach autocmd, and global "*")
nvc_lsp.defaults()

-- Consistent diagnostic configuration (keeps errors visible during edit, sorts by severity)
vim.diagnostic.config({
  update_in_insert = true,
  severity_sort = true,
  virtual_text = {
    prefix = "",
    spacing = 2,
    format = function(diagnostic)
      local max_len = 50
      if #diagnostic.message > max_len then
        return string.sub(diagnostic.message, 1, max_len) .. "…"
      end
      return diagnostic.message
    end,
  },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "󰅙",
      [vim.diagnostic.severity.WARN] = "",
      [vim.diagnostic.severity.INFO] = "󰋼",
      [vim.diagnostic.severity.HINT] = "󰌵",
    },
  },
  underline = true,
  float = {
    border = "rounded",
    source = "always",
    focusable = false,
  },
})


-- 1. Go Config (completeUnimported + placeholders + staticcheck)
vim.lsp.config("gopls", {
  cmd = { mason_bin .. "/gopls" },
  filetypes = { "go", "gomod", "gowork", "gotmpl" },
  root_markers = { "go.work", "go.mod", ".git" },
  settings = {
    gopls = {
      completeUnimported = true,
      usePlaceholders = true,
      analyses = {
        unusedparams = true,
        shadow = true,
      },
      staticcheck = true,
      gofumpt = true,
      hints = {
        assignVariableTypes = true,
        compositeLiteralFields = true,
        compositeLiteralTypes = true,
        constantValues = true,
        functionTypeParameters = true,
        parameterNames = true,
        rangeVariableTypes = true,
      },
    },
  },
})
vim.lsp.enable("gopls")

-- 2. C/C++ Config (IWYU auto-include + detailed completion + placeholders)
vim.lsp.config("clangd", {
  cmd = {
    mason_bin .. "/clangd",
    "--background-index",
    "--clang-tidy",
    "--header-insertion=iwyu",
    "--completion-style=detailed",
    "--function-arg-placeholders",
    "--fallback-style=llvm",
  },
  filetypes = { "c", "cpp", "objc", "objcpp", "cuda", "proto" },
  root_markers = { ".clangd", ".clang-tidy", ".clang-format", "compile_commands.json", "compile_flags.txt", "configure.ac", ".git" },
})
vim.lsp.enable("clangd")

-- 3. TypeScript / JavaScript Config (ts_ls)
vim.lsp.config("ts_ls", {
  cmd = { mason_bin .. "/typescript-language-server", "--stdio" },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  root_markers = { "tsconfig.json", "package.json", "jsconfig.json", ".git" },
  capabilities = nvc_lsp.capabilities,
  flags = {
    debounce_text_changes = 150,
  },
  init_options = {
    preferences = {
      includeCompletionsForModuleExports = true,
      includeCompletionsForImportStatements = true,
      includeCompletionsWithInsertText = true,
      includePackageJsonAutoImports = "auto",
      importModuleSpecifierPreference = "project-relative",
      importModuleSpecifierEnding = "minimal",
      allowIncompleteCompletions = true,
      preferTypeOnlyAutoImports = false,
      autoImportFileExcludePatterns = {
        "**/node_modules/@types/node/**",
      },
    },
  },
  settings = {
    javascript = {
      suggest = {
        completeFunctionCalls = true,
      },
      preferences = {
        includeCompletionsForModuleExports = true,
        includeCompletionsForImportStatements = true,
        includeCompletionsWithInsertText = true,
        includePackageJsonAutoImports = "auto",
        importModuleSpecifierPreference = "project-relative",
        importModuleSpecifierEnding = "minimal",
        allowIncompleteCompletions = true,
        preferTypeOnlyAutoImports = false,
        autoImportFileExcludePatterns = {
          "**/node_modules/@types/node/**",
        },
      },
      inlayHints = {
        includeInlayParameterNameHints = "all",
        includeInlayParameterNameHintsWhenArgumentMatchesName = false,
        includeInlayFunctionParameterTypeHints = true,
        includeInlayVariableTypeHints = true,
        includeInlayPropertyDeclarationTypeHints = true,
        includeInlayFunctionLikeReturnTypeHints = true,
        includeInlayEnumMemberValueHints = true,
      },
    },
    typescript = {
      suggest = {
        completeFunctionCalls = true,
      },
      preferences = {
        includeCompletionsForModuleExports = true,
        includeCompletionsForImportStatements = true,
        includeCompletionsWithInsertText = true,
        includePackageJsonAutoImports = "auto",
        importModuleSpecifierPreference = "project-relative",
        importModuleSpecifierEnding = "minimal",
        allowIncompleteCompletions = true,
        preferTypeOnlyAutoImports = false,
        autoImportFileExcludePatterns = {
          "**/node_modules/@types/node/**",
        },
      },
      inlayHints = {
        includeInlayParameterNameHints = "all",
        includeInlayParameterNameHintsWhenArgumentMatchesName = false,
        includeInlayFunctionParameterTypeHints = true,
        includeInlayVariableTypeHints = true,
        includeInlayPropertyDeclarationTypeHints = true,
        includeInlayFunctionLikeReturnTypeHints = true,
        includeInlayEnumMemberValueHints = true,
      },
    },
  },
  commands = {
    OrganizeImports = {
      function()
        local params = {
          command = "_typescript.organizeImports",
          arguments = { vim.api.nvim_buf_get_name(0) },
        }
        vim.lsp.buf.execute_command(params)
      end,
      description = "Organize Imports",
    },
    AddMissingImports = {
      function()
        local params = {
          command = "_typescript.addMissingImports",
          arguments = { vim.api.nvim_buf_get_name(0) },
        }
        vim.lsp.buf.execute_command(params)
      end,
      description = "Add all missing imports",
    },
  },
})
vim.lsp.enable("ts_ls")

-- 4. Tailwind CSS
vim.lsp.config("tailwindcss", {
  cmd = { mason_bin .. "/tailwindcss-language-server", "--stdio" },
  filetypes = { "html", "css", "scss", "javascript", "javascriptreact", "typescript", "typescriptreact" },
  root_markers = { "tailwind.config.js", "tailwind.config.ts", "tailwind.config.cjs", "tailwind.config.mjs", "postcss.config.js", "package.json", ".git" },
})
vim.lsp.enable("tailwindcss")

-- 5. Arduino Config (using dynamic wrapper)
local arduino_capabilities = vim.deepcopy(nvc_lsp.capabilities)
if arduino_capabilities.textDocument then
  arduino_capabilities.textDocument.semanticTokens = nil
end
if arduino_capabilities.workspace then
  arduino_capabilities.workspace.semanticTokens = nil
end

vim.lsp.config("arduino_language_server", {
  cmd = {
    "/home/mudoker/.local/bin/arduino-language-server-wrapper",
  },
  filetypes = { "arduino" },
  root_markers = { "sketch.yaml", ".git" },
  capabilities = arduino_capabilities,
})
vim.lsp.enable("arduino_language_server")

-- 6. Taplo (TOML & Cargo.toml)
vim.lsp.config("taplo", {
  cmd = { mason_bin .. "/taplo", "lsp", "stdio" },
  filetypes = { "toml" },
  root_markers = { "Cargo.toml", ".git" },
})
vim.lsp.enable("taplo")

