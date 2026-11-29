local M = {}

-- State per split direction:
-- "sp" for horizontal split, "vsp" for vertical split
local state = {
  sp = {
    win = nil,
    active_idx = 1,
    tabs = {}, -- [idx] = { buf = bufnr }
    size = 0.35,
  },
  vsp = {
    win = nil,
    active_idx = 1,
    tabs = {}, -- [idx] = { buf = bufnr }
    size = 0.46,
  },
}

local function get_shell()
  if vim.fn.executable("fish") == 1 then
    return "fish"
  end
  return vim.o.shell
end

local function update_winbar(direction)
  local slot = state[direction]
  if not slot.win or not vim.api.nvim_win_is_valid(slot.win) then
    return
  end

  local label = (direction == "sp") and " Term (H)" or " Term (V)"
  local parts = { "%#St_LspStatus# " .. label .. " %#Normal#│" }

  -- Collect all tab indices that exist
  local indices_set = {}
  for idx, tab in pairs(slot.tabs) do
    if tab.buf and vim.api.nvim_buf_is_valid(tab.buf) then
      indices_set[idx] = true
    end
  end
  if slot.active_idx then
    indices_set[slot.active_idx] = true
  end

  local indices = {}
  for idx in pairs(indices_set) do
    table.insert(indices, idx)
  end
  table.sort(indices)

  for _, i in ipairs(indices) do
    if i == slot.active_idx then
      table.insert(parts, "%#TbLineBufOn# [" .. i .. ":fish] %#Normal#")
    else
      table.insert(parts, "%#TbLineBufOff# " .. i .. ":fish %#Normal#")
    end
  end

  pcall(function()
    vim.wo[slot.win].winbar = table.concat(parts, " ")
  end)
end

local function create_term_buf(direction, idx)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].buflisted = false
  vim.bo[buf].filetype = "NvTerm_" .. direction

  local name = string.format("term://%s_%d_%d", direction, idx, os.time())
  pcall(vim.api.nvim_buf_set_name, buf, name)

  return buf
end

local function open_or_focus_win(direction)
  local slot = state[direction]
  local win_valid = slot.win and vim.api.nvim_win_is_valid(slot.win)

  if not win_valid then
    if direction == "sp" then
      vim.cmd("botright sp")
      slot.win = vim.api.nvim_get_current_win()
      local height = math.floor(vim.o.lines * slot.size)
      if height > 3 then
        pcall(vim.api.nvim_win_set_height, slot.win, height)
      end
    else
      vim.cmd("botright vsp")
      slot.win = vim.api.nvim_get_current_win()
      local width = math.floor(vim.o.columns * slot.size)
      if width > 10 then
        pcall(vim.api.nvim_win_set_width, slot.win, width)
      end
    end

    vim.wo[slot.win].number = false
    vim.wo[slot.win].relativenumber = false
    vim.wo[slot.win].signcolumn = "no"
    vim.wo[slot.win].foldcolumn = "0"
    vim.wo[slot.win].wrap = false
    vim.wo[slot.win].winfixheight = (direction == "sp")
    vim.wo[slot.win].winfixwidth = (direction == "vsp")
  else
    vim.api.nvim_set_current_win(slot.win)
  end
  return slot.win
end

-- Create a brand new terminal tab
M.new_tab = function(direction)
  local slot = state[direction]
  open_or_focus_win(direction)

  -- Find the lowest unused tab index >= 1
  local new_idx = 1
  while slot.tabs[new_idx] and slot.tabs[new_idx].buf and vim.api.nvim_buf_is_valid(slot.tabs[new_idx].buf) do
    new_idx = new_idx + 1
  end

  local buf = create_term_buf(direction, new_idx)
  vim.api.nvim_win_set_buf(slot.win, buf)
  vim.fn.termopen(get_shell())
  slot.tabs[new_idx] = { buf = buf }
  slot.active_idx = new_idx

  update_winbar(direction)
  vim.cmd("startinsert")
end

-- Toggle show/hide for the terminal split window
M.toggle = function(direction)
  local slot = state[direction]
  local win_valid = slot.win and vim.api.nvim_win_is_valid(slot.win)
  local cur_win = vim.api.nvim_get_current_win()

  -- If terminal window is open and currently focused -> hide/close it
  if win_valid and cur_win == slot.win then
    pcall(vim.api.nvim_win_close, slot.win, true)
    slot.win = nil
    return
  end

  -- If terminal window is open but unfocused -> focus it
  if win_valid then
    vim.api.nvim_set_current_win(slot.win)
    vim.cmd("startinsert")
    return
  end

  -- If terminal window is closed -> restore it on the last active tab (or tab 1)
  local target_idx = slot.active_idx or 1
  local tab = slot.tabs[target_idx]
  if not tab or not tab.buf or not vim.api.nvim_buf_is_valid(tab.buf) then
    -- Find any existing valid tab
    target_idx = next(slot.tabs) or 1
  end

  M.toggle_tab(direction, target_idx)
end

M.toggle_tab = function(direction, idx)
  idx = tonumber(idx) or (vim.v.count > 0 and vim.v.count or 1)
  local slot = state[direction]
  local win_valid = slot.win and vim.api.nvim_win_is_valid(slot.win)
  local cur_win = vim.api.nvim_get_current_win()

  -- If window is open and focused on the SAME tab -> Toggle close
  if win_valid and cur_win == slot.win and slot.active_idx == idx then
    pcall(vim.api.nvim_win_close, slot.win, true)
    slot.win = nil
    return
  end

  open_or_focus_win(direction)

  -- Ensure buffer for requested tab exists
  local tab = slot.tabs[idx]
  if not tab or not tab.buf or not vim.api.nvim_buf_is_valid(tab.buf) then
    local buf = create_term_buf(direction, idx)
    vim.api.nvim_win_set_buf(slot.win, buf)
    vim.fn.termopen(get_shell())
    slot.tabs[idx] = { buf = buf }
  else
    vim.api.nvim_win_set_buf(slot.win, tab.buf)
  end

  slot.active_idx = idx
  update_winbar(direction)
  vim.cmd("startinsert")
end

-- Handle process exit in terminal buffers
vim.api.nvim_create_autocmd("TermClose", {
  callback = function(args)
    local closed_buf = args.buf
    for direction, slot in pairs(state) do
      for idx, tab in pairs(slot.tabs) do
        if tab.buf == closed_buf then
          slot.tabs[idx] = nil
          if slot.win and vim.api.nvim_win_is_valid(slot.win) then
            local next_idx, next_tab = next(slot.tabs)
            if next_idx and next_tab and vim.api.nvim_buf_is_valid(next_tab.buf) then
              slot.active_idx = next_idx
              vim.api.nvim_win_set_buf(slot.win, next_tab.buf)
              update_winbar(direction)
            else
              pcall(vim.api.nvim_win_close, slot.win, true)
              slot.win = nil
            end
          end
          break
        end
      end
    end
  end,
})

-- Handle manual window close
vim.api.nvim_create_autocmd("WinClosed", {
  callback = function(args)
    local closed_win = tonumber(args.match)
    for _, slot in pairs(state) do
      if slot.win == closed_win then
        slot.win = nil
      end
    end
  end,
})

return M
