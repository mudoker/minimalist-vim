local bufnr = vim.api.nvim_get_current_buf()
local filename = vim.fs.basename(vim.api.nvim_buf_get_name(bufnr))

if filename == "Cargo.toml" then
  local ok, crates = pcall(require, "crates")
  if ok then
    local map = vim.keymap.set

    map("n", "<leader>ct", crates.toggle, { buffer = bufnr, desc = "Crates: Toggle UI" })
    map("n", "<leader>cr", crates.reload, { buffer = bufnr, desc = "Crates: Reload" })
    map("n", "<leader>cv", crates.show_versions_popup, { buffer = bufnr, desc = "Crates: Show Versions" })
    map("n", "<leader>cf", crates.show_features_popup, { buffer = bufnr, desc = "Crates: Show Features" })
    map("n", "<leader>cd", crates.show_dependencies_popup, { buffer = bufnr, desc = "Crates: Show Dependencies" })
    map("n", "<leader>cu", crates.update_crate, { buffer = bufnr, desc = "Crates: Update Crate" })
    map("v", "<leader>cu", crates.update_crates, { buffer = bufnr, desc = "Crates: Update Selected" })
    map("n", "<leader>ca", crates.update_all_crates, { buffer = bufnr, desc = "Crates: Update All" })
    map("n", "<leader>cU", crates.upgrade_crate, { buffer = bufnr, desc = "Crates: Upgrade Crate" })
    map("v", "<leader>cU", crates.upgrade_crates, { buffer = bufnr, desc = "Crates: Upgrade Selected" })
    map("n", "<leader>cA", crates.upgrade_all_crates, { buffer = bufnr, desc = "Crates: Upgrade All" })
    map("n", "<leader>ch", crates.open_homepage, { buffer = bufnr, desc = "Crates: Open Homepage" })
    map("n", "<leader>cR", crates.open_repository, { buffer = bufnr, desc = "Crates: Open Repository" })
    map("n", "<leader>cD", crates.open_documentation, { buffer = bufnr, desc = "Crates: Open Documentation" })
    map("n", "<leader>cC", crates.open_crates_io, { buffer = bufnr, desc = "Crates: Open Crates.io" })
  end
end
