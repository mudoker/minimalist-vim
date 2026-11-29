require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")
map("n", "<leader>gg", "<cmd>LazyGit<CR>", { desc = "Open LazyGit" })
map("n", "<leader>mp", "<cmd>MarkdownPreview<CR>", { desc = "Markdown Preview" })
map("n", "<leader>qq", "<cmd>qa<CR>", { desc = "Quit all windows and exit Neovim" })
map("n", "<leader>qw", "<cmd>wqa<CR>", { desc = "Save all and exit Neovim" })
-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")

-- Diagnostics
map("n", "gl", function()
  vim.diagnostic.open_float(nil, { border = "rounded", source = "always" })
end, { desc = "LSP diagnostic float (instant)" })

map("n", "<leader>df", function()
  vim.diagnostic.open_float(nil, { border = "rounded", source = "always" })
end, { desc = "LSP diagnostic float" })

map("n", "[d", vim.diagnostic.goto_prev, { desc = "LSP previous diagnostic" })
map("n", "]d", vim.diagnostic.goto_next, { desc = "LSP next diagnostic" })
map("n", "[e", function()
  vim.diagnostic.goto_prev({ severity = vim.diagnostic.severity.ERROR })
end, { desc = "LSP previous error" })
map("n", "]e", function()
  vim.diagnostic.goto_next({ severity = vim.diagnostic.severity.ERROR })
end, { desc = "LSP next error" })
map("n", "<leader>dl", vim.diagnostic.setloclist, { desc = "LSP diagnostics in loclist" })
map("n", "<leader>qf", vim.diagnostic.setqflist, { desc = "LSP diagnostics in quickfix" })

-- Multi-tab terminal splits:
-- NEW terminal tab:    Alt+h n (<A-h>n) for horizontal, Alt+k n / Alt+v n (<A-k>n / <A-v>n) for vertical
-- TOGGLE show/hide:    Alt+Shift+h (<A-H>) for horizontal, Alt+Shift+k / Alt+Shift+v (<A-K> / <A-V>) for vertical
-- SWITCH/CREATE tab N: Alt+h[0-9] or Alt+H[0-9], Alt+k[0-9] or Alt+K[0-9], Alt+v[0-9] or Alt+V[0-9]
local term_tabs = require "configs.term_tabs"

-- Unmap sole Alt+h, Alt+k, Alt+v to prevent delay/conflict with Alt+h n and Alt+h [0-9]
for _, mode in ipairs({ "n", "t", "i" }) do
  pcall(vim.keymap.del, mode, "<A-h>")
  pcall(vim.keymap.del, mode, "<A-k>")
  pcall(vim.keymap.del, mode, "<A-v>")
end

-- Horizontal terminals:
-- <A-h>n creates a NEW terminal tab (or opens if closed)
map({ "n", "t", "i" }, "<A-h>n", function()
  term_tabs.new_tab("sp")
end, { desc = "Create new horizontal terminal tab" })

-- <A-H> (Alt+Shift+h) toggles show / hide
map({ "n", "t", "i" }, "<A-H>", function()
  term_tabs.toggle("sp")
end, { desc = "Toggle horizontal terminal window" })

-- Numbered horizontal tabs (1-10)
for i = 1, 9 do
  map({ "n", "t" }, "<A-h>" .. i, function()
    term_tabs.toggle_tab("sp", i)
  end, { desc = "Horizontal terminal tab " .. i })

  map({ "n", "t" }, "<A-H>" .. i, function()
    term_tabs.toggle_tab("sp", i)
  end, { desc = "Horizontal terminal tab " .. i })
end

map({ "n", "t" }, "<A-h>0", function()
  term_tabs.toggle_tab("sp", 10)
end, { desc = "Horizontal terminal tab 10" })

map({ "n", "t" }, "<A-H>0", function()
  term_tabs.toggle_tab("sp", 10)
end, { desc = "Horizontal terminal tab 10" })

-- Vertical terminals:
-- <A-k>n and <A-v>n create a NEW terminal tab (or open if closed)
map({ "n", "t", "i" }, "<A-k>n", function()
  term_tabs.new_tab("vsp")
end, { desc = "Create new vertical terminal tab" })

map({ "n", "t", "i" }, "<A-v>n", function()
  term_tabs.new_tab("vsp")
end, { desc = "Create new vertical terminal tab" })

-- <A-K> and <A-V> (Alt+Shift+k / Alt+Shift+v) toggle show / hide
map({ "n", "t", "i" }, "<A-K>", function()
  term_tabs.toggle("vsp")
end, { desc = "Toggle vertical terminal window" })

map({ "n", "t", "i" }, "<A-V>", function()
  term_tabs.toggle("vsp")
end, { desc = "Toggle vertical terminal window" })

-- Numbered vertical tabs (1-10)
for i = 1, 9 do
  map({ "n", "t" }, "<A-k>" .. i, function()
    term_tabs.toggle_tab("vsp", i)
  end, { desc = "Vertical terminal tab " .. i })

  map({ "n", "t" }, "<A-K>" .. i, function()
    term_tabs.toggle_tab("vsp", i)
  end, { desc = "Vertical terminal tab " .. i })

  map({ "n", "t" }, "<A-v>" .. i, function()
    term_tabs.toggle_tab("vsp", i)
  end, { desc = "Vertical terminal tab " .. i })

  map({ "n", "t" }, "<A-V>" .. i, function()
    term_tabs.toggle_tab("vsp", i)
  end, { desc = "Vertical terminal tab " .. i })
end

map({ "n", "t" }, "<A-k>0", function()
  term_tabs.toggle_tab("vsp", 10)
end, { desc = "Vertical terminal tab 10" })

map({ "n", "t" }, "<A-K>0", function()
  term_tabs.toggle_tab("vsp", 10)
end, { desc = "Vertical terminal tab 10" })

map({ "n", "t" }, "<A-v>0", function()
  term_tabs.toggle_tab("vsp", 10)
end, { desc = "Vertical terminal tab 10" })

map({ "n", "t" }, "<A-V>0", function()
  term_tabs.toggle_tab("vsp", 10)
end, { desc = "Vertical terminal tab 10" })

-- Leader shortcuts for creating new terminals
map("n", "<leader>th", function()
  term_tabs.new_tab("sp")
end, { desc = "New horizontal terminal tab" })

map("n", "<leader>tv", function()
  term_tabs.new_tab("vsp")
end, { desc = "New vertical terminal tab" })

-- ============================================================================
-- Auto-Import & LSP Code Actions
-- ============================================================================
local function run_auto_import()
  local ft = vim.bo.filetype
  if ft == "typescript" or ft == "typescriptreact" or ft == "javascript" or ft == "javascriptreact" then
    local clients = vim.lsp.get_clients({ bufnr = 0, name = "ts_ls" })
    if #clients > 0 then
      clients[1]:exec_cmd({
        command = "_typescript.addMissingImports",
        arguments = { vim.api.nvim_buf_get_name(0) },
      }, { bufnr = 0 }, function(err)
        if not err then
          vim.notify("Auto-imported missing packages", vim.log.levels.INFO)
          return
        end
        vim.lsp.buf.code_action({
          filter = function(a)
            return a.title:lower():match("import") or (a.kind and a.kind:match("source.addMissingImports"))
          end,
          apply = true,
        })
      end)
      return
    end
  end

  -- General LSP fallback: apply import quickfix or show code action
  vim.lsp.buf.code_action({
    filter = function(action)
      return action.title:lower():match("import") or (action.kind and action.kind:match("import"))
    end,
    apply = true,
  })
end

local function run_organize_imports()
  local ft = vim.bo.filetype
  if ft == "typescript" or ft == "typescriptreact" or ft == "javascript" or ft == "javascriptreact" then
    local clients = vim.lsp.get_clients({ bufnr = 0, name = "ts_ls" })
    if #clients > 0 then
      clients[1]:exec_cmd({
        command = "_typescript.organizeImports",
        arguments = { vim.api.nvim_buf_get_name(0) },
      }, { bufnr = 0 })
      vim.notify("Organized imports", vim.log.levels.INFO)
      return
    end
  end

  vim.lsp.buf.code_action({
    filter = function(action)
      return action.kind and action.kind:match("source.organizeImports")
    end,
    apply = true,
  })
end

vim.api.nvim_create_user_command("AutoImport", run_auto_import, { desc = "Auto-import missing modules / packages" })
vim.api.nvim_create_user_command("OrganizeImports", run_organize_imports, { desc = "Organize and clean imports" })
vim.api.nvim_create_user_command("Format", function()
  require("conform").format({ lsp_fallback = true })
end, { desc = "Format file with conform / LSP" })

map("n", "<leader>ai", run_auto_import, { desc = "LSP auto import missing modules" })
map("n", "<leader>oi", run_organize_imports, { desc = "LSP organize imports" })
map("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "LSP code action / import quickfix" })
map({ "n", "v" }, "<leader>fm", function()
  require("conform").format({ lsp_fallback = true })
end, { desc = "Format buffer or selection" })

-- Keep cursor centered during half-page jumps and search navigation
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll half-page down and center cursor" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll half-page up and center cursor" })
map("n", "n", "nzzzv", { desc = "Next search match and center cursor" })
map("n", "N", "Nzzzv", { desc = "Previous search match and center cursor" })

-- Ergonomic readable layout (shifts editor off the left screen bezel into reading zone)
map("n", "<leader>z", "<cmd>ReadableLayoutToggle<CR>", { desc = "Toggle readable layout padding" })
map("n", "<leader>lr", "<cmd>ReadableLayoutToggle<CR>", { desc = "Toggle readable layout padding" })




