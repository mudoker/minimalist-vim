local M = {}

M.defaults = {
  min_columns = 95,   -- Under 95 columns, gap automatically shrinks to 0
  auto_enable = true, -- Automatically manage left padding on code buffers
}

M.options = vim.deepcopy(M.defaults)

local state = {
  enabled = false,
  left_win = nil,
  left_buf = nil,
  main_win = nil,
  user_override_pad = nil,
}

local augroup = vim.api.nvim_create_augroup("ReadableLayout", { clear = true })

-- Responsive left padding calculation:
-- Shrinks smoothly on smaller screens down to 0, expands modestly on wide displays
local function get_responsive_left_pad()
  if state.user_override_pad and type(state.user_override_pad) == "number" then
    return state.user_override_pad
  end

  local cols = vim.o.columns
  if cols < M.options.min_columns then
    return 0
  end

  -- Scale smoothly: ~5.5% of screen columns, clamped between 4 and 16
  local pad = math.floor(cols * 0.055)
  return math.max(4, math.min(16, pad))
end

-- Detect if NvimTree (or another left sidebar) is open
local function is_tree_open()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_is_valid(win) then
      local buf = vim.api.nvim_win_get_buf(win)
      if vim.bo[buf].filetype == "NvimTree" then
        return true
      end
    end
  end
  return false
end

local function create_pad_buffer()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].buflisted = false
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].filetype = "readable_pad"
  return buf
end

local function apply_pad_window_opts(win)
  if not win or not vim.api.nvim_win_is_valid(win) then return end
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.wo[win].signcolumn = "no"
  vim.wo[win].foldcolumn = "0"
  vim.wo[win].cursorline = false
  vim.wo[win].cursorcolumn = false
  vim.wo[win].winfixwidth = true
  vim.wo[win].winfixheight = true
  vim.wo[win].winhighlight = "Normal:Normal,NormalNC:NormalNC,EndOfBuffer:Normal,SignColumn:Normal"
end

function M.disable()
  if not state.enabled and not state.left_win then return end
  state.enabled = false

  if state.left_win and vim.api.nvim_win_is_valid(state.left_win) then
    pcall(vim.api.nvim_win_close, state.left_win, true)
  end

  state.left_win = nil
  state.left_buf = nil

  if state.main_win and vim.api.nvim_win_is_valid(state.main_win) then
    pcall(vim.api.nvim_set_current_win, state.main_win)
  end
end

function M.enable(opts)
  opts = opts or {}
  if opts.left_pad then
    state.user_override_pad = opts.left_pad
  end

  local left_pad = get_responsive_left_pad()

  -- If tree is already occupying the left side or screen is too small, collapse padding
  if is_tree_open() or left_pad <= 0 then
    if state.left_win and vim.api.nvim_win_is_valid(state.left_win) then
      pcall(vim.api.nvim_win_close, state.left_win, true)
      state.left_win = nil
      state.left_buf = nil
    end
    state.enabled = false
    return
  end

  local cur_win = vim.api.nvim_get_current_win()
  local cur_buf = vim.api.nvim_get_current_buf()
  local buftype = vim.bo[cur_buf].buftype
  local ft = vim.bo[cur_buf].filetype

  -- Avoid activating inside special/plugin buffers
  if buftype == "nofile" or buftype == "terminal" or buftype == "prompt" or buftype == "quickfix" then
    return
  end
  if ft == "NvimTree" or ft == "lazy" or ft == "mason" or ft == "help" then
    return
  end

  state.main_win = cur_win

  -- If padding window already exists, adjust its width responsively
  if state.left_win and vim.api.nvim_win_is_valid(state.left_win) then
    pcall(vim.api.nvim_win_set_width, state.left_win, left_pad)
    state.enabled = true
    return
  end

  -- Create responsive left padding window (NO right padding — editor expands to right edge)
  state.left_buf = create_pad_buffer()
  local ok_l, lwin = pcall(vim.api.nvim_open_win, state.left_buf, false, {
    split = "left",
    win = state.main_win,
    width = left_pad,
  })

  if ok_l then
    state.left_win = lwin
    apply_pad_window_opts(state.left_win)
  end

  state.enabled = true
  pcall(vim.api.nvim_set_current_win, state.main_win)
end

function M.toggle(opts)
  if state.enabled then
    M.disable()
  else
    M.enable(opts)
  end
end

function M.is_enabled()
  return state.enabled
end

function M.setup(opts)
  if opts then
    M.options = vim.tbl_deep_extend("force", M.options, opts)
  end

  -- Prevent cursor from accidentally landing inside the left pad window
  vim.api.nvim_create_autocmd("WinEnter", {
    group = augroup,
    callback = function()
      local win = vim.api.nvim_get_current_win()
      if state.left_win and win == state.left_win then
        if state.main_win and vim.api.nvim_win_is_valid(state.main_win) then
          vim.api.nvim_set_current_win(state.main_win)
        end
      end
    end,
  })

  -- Window resize handling: recalculate left padding responsively
  vim.api.nvim_create_autocmd("VimResized", {
    group = augroup,
    callback = function()
      if state.enabled or M.options.auto_enable then
        M.enable()
      end
    end,
  })

  -- Auto-enable responsive left padding on regular buffers, auto-collapse when tree opens
  if M.options.auto_enable then
    vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
      group = augroup,
      callback = function(args)
        local buftype = vim.bo[args.buf].buftype
        local ft = vim.bo[args.buf].filetype

        if ft == "NvimTree" then
          -- Tree opened: collapse left pad so tree sits on the bezel
          if state.left_win and vim.api.nvim_win_is_valid(state.left_win) then
            pcall(vim.api.nvim_win_close, state.left_win, true)
            state.left_win = nil
            state.left_buf = nil
          end
          return
        end

        if buftype == "" and ft ~= "" and ft ~= "lazy" and ft ~= "mason" and ft ~= "help" then
          vim.schedule(function()
            if not is_tree_open() then
              M.enable()
            end
          end)
        end
      end,
    })
  end

  -- User commands
  vim.api.nvim_create_user_command("ReadableLayout", function(cmd_opts)
    local args = vim.split(vim.trim(cmd_opts.args), "%s+")
    if #args >= 1 and args[1] ~= "" then
      M.enable({ left_pad = tonumber(args[1]) })
    else
      M.toggle()
    end
  end, { nargs = "?", desc = "Toggle or customize responsive left padding ([left_pad])" })

  vim.api.nvim_create_user_command("ReadableLayoutToggle", function()
    M.toggle()
  end, { desc = "Toggle responsive left padding" })
end

return M
