local bufnr = vim.api.nvim_get_current_buf()
local map = vim.keymap.set

-- Code Actions with rust-analyzer grouping
map("n", "<leader>ca", function()
  vim.cmd.RustLsp("codeAction")
end, { buffer = bufnr, desc = "Rust: Code Action" })

-- Enhanced Hover (actions + docs)
map("n", "K", function()
  vim.cmd.RustLsp({ "hover", "actions" })
end, { buffer = bufnr, desc = "Rust: Hover Actions" })

-- Runnables (cargo run / test selection)
map("n", "<leader>rr", function()
  vim.cmd.RustLsp("runnables")
end, { buffer = bufnr, desc = "Rust: Runnables" })

-- Debuggables (cargo debug selection via codelldb)
map("n", "<leader>rd", function()
  vim.cmd.RustLsp("debuggables")
end, { buffer = bufnr, desc = "Rust: Debuggables" })

-- Explain Error under cursor
map("n", "<leader>re", function()
  vim.cmd.RustLsp({ "explainError", "current" })
end, { buffer = bufnr, desc = "Rust: Explain Error" })

-- Render Diagnostic (borrow checker diagrams, etc.)
map("n", "<leader>rD", function()
  vim.cmd.RustLsp({ "renderDiagnostic", "current" })
end, { buffer = bufnr, desc = "Rust: Render Diagnostic" })

-- Expand Macro recursively
map("n", "<leader>rm", function()
  vim.cmd.RustLsp("expandMacro")
end, { buffer = bufnr, desc = "Rust: Expand Macro" })

-- Open Cargo.toml
map("n", "<leader>rc", function()
  vim.cmd.RustLsp("openCargo")
end, { buffer = bufnr, desc = "Rust: Open Cargo.toml" })

-- Open docs.rs documentation for symbol
map("n", "<leader>ro", function()
  vim.cmd.RustLsp("openDocs")
end, { buffer = bufnr, desc = "Rust: Open docs.rs" })

-- View Crate Graph
map("n", "<leader>rg", function()
  vim.cmd.RustLsp("crateGraph")
end, { buffer = bufnr, desc = "Rust: Crate Graph" })

-- Toggle Inlay Hints
map("n", "<leader>th", function()
  if vim.lsp.inlay_hint then
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
  end
end, { buffer = bufnr, desc = "Rust: Toggle Inlay Hints" })
