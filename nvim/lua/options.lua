require "nvchad.options"

-- add yours here!

-- local o = vim.o
-- o.cursorlineopt ='both' -- to enable cursorline!
--
vim.opt.autoread = true -- enable auto read

local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
if not string.find(vim.env.PATH, mason_bin, 1, true) then
  vim.env.PATH = mason_bin .. ":" .. vim.env.PATH
end

-- Clean line wrapping: wrap at word boundaries instead of chopping words at the screen edge
vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.breakindent = true
vim.opt.showbreak = "↳ "

-- System terminal shell (Fish)
if vim.fn.executable("fish") == 1 then
  vim.opt.shell = "fish"
  vim.env.SHELL = "/usr/bin/fish"
end

-- Performance & Responsiveness
vim.opt.updatetime = 200 -- snappy CursorHold, LSP hover, and Git gutter updates
vim.opt.timeoutlen = 300 -- snappy keychord response
vim.opt.history = 1000   -- keep command history fast and light
vim.opt.synmaxcol = 300  -- don't syntax-highlight giant single lines (huge perf boost on minified files)

-- Keep cursor vertically centered on the screen when scrolling or moving
vim.opt.scrolloff = 999

-- Clean bottom layout: eliminates the blank command-line row under statusline
vim.opt.cmdheight = 0





