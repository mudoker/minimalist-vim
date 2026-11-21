-- This file needs to have same structure as nvconfig.lua 
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua
-- Please read that file to know all available options :( 

---@type ChadrcConfig
local M = {}

M.base46 = {
	theme = "catppuccin",
	transparency = true,

	hl_add = {
		-- Pastel File & Folder Icons (Soft Green & Blue tones, NO yellow)
		DevIconTsx = { fg = "#89DCEB", bold = true },
		DevIconTSX = { fg = "#89DCEB", bold = true },
		DevIconTypeScriptReact = { fg = "#89DCEB", bold = true },
		DevIconTs = { fg = "#89B4FA", bold = true },
		DevIconts = { fg = "#89B4FA", bold = true },
		DevIconTypeScript = { fg = "#89B4FA", bold = true },
		DevIconJsx = { fg = "#89DCEB", bold = true },
		DevIconJSX = { fg = "#89DCEB", bold = true },
		DevIconJs = { fg = "#A6E3A1", bold = true },
		DevIconjs = { fg = "#A6E3A1", bold = true },
		DevIconJavaScript = { fg = "#A6E3A1", bold = true },
		DevIconJson = { fg = "#94E2D5", bold = true },
		DevIconjson = { fg = "#94E2D5", bold = true },
		DevIconHtml = { fg = "#74C7EC", bold = true },
		DevIconhtml = { fg = "#74C7EC", bold = true },
		DevIconCss = { fg = "#89B4FA", bold = true },
		DevIconcss = { fg = "#89B4FA", bold = true },
		DevIconScss = { fg = "#B4BEFE", bold = true },
		DevIconscss = { fg = "#B4BEFE", bold = true },
		DevIconLua = { fg = "#89B4FA", bold = true },
		DevIconlua = { fg = "#89B4FA", bold = true },
		DevIconRust = { fg = "#74C7EC", bold = true },
		DevIconrust = { fg = "#74C7EC", bold = true },
		DevIconrs = { fg = "#74C7EC", bold = true },
		DevIconMd = { fg = "#CBA6F7", bold = true },
		DevIconmd = { fg = "#CBA6F7", bold = true },
		DevIconMarkdown = { fg = "#CBA6F7", bold = true },
		DevIconSh = { fg = "#A6E3A1", bold = true },
		DevIconsh = { fg = "#A6E3A1", bold = true },
		DevIconBash = { fg = "#A6E3A1", bold = true },
		DevIconZsh = { fg = "#A6E3A1", bold = true },
		DevIconFish = { fg = "#89DCEB", bold = true },
		DevIconDefault = { fg = "#BAC2DE", bold = true },

		-- Folders: Soft Pastel Mint & Blue (NO yellow)
		NvimTreeFolderIcon = { fg = "#A6E3A1" },
		NvimTreeOpenedFolderIcon = { fg = "#89DCEB" },
		NvimTreeFolderName = { fg = "#CDD6F4" },
		NvimTreeOpenedFolderName = { fg = "#89B4FA", bold = true },
		NvimTreeEmptyFolderName = { fg = "#6C7086" },
		NvimTreeGitDirty = { fg = "#F38BA8", bold = true },
		NvimTreeGitNew = { fg = "#A6E3A1", bold = true },

		-- Soft Pastel Statusline Highlights (Rounded Dashboard Pills)
		St_NormalMode = { fg = "#11111B", bg = "#89B4FA", bold = true },
		St_NormalModeSep = { fg = "#89B4FA", bg = "NONE" },
		St_InsertMode = { fg = "#11111B", bg = "#A6E3A1", bold = true },
		St_InsertModeSep = { fg = "#A6E3A1", bg = "NONE" },
		St_VisualMode = { fg = "#11111B", bg = "#CBA6F7", bold = true },
		St_VisualModeSep = { fg = "#CBA6F7", bg = "NONE" },
		St_CommandMode = { fg = "#11111B", bg = "#94E2D5", bold = true },
		St_CommandModeSep = { fg = "#94E2D5", bg = "NONE" },
		St_TerminalMode = { fg = "#11111B", bg = "#89DCEB", bold = true },
		St_TerminalModeSep = { fg = "#89DCEB", bg = "NONE" },
		St_NTerminalMode = { fg = "#11111B", bg = "#74C7EC", bold = true },
		St_NTerminalModeSep = { fg = "#74C7EC", bg = "NONE" },
		St_ReplaceMode = { fg = "#11111B", bg = "#F38BA8", bold = true },
		St_ReplaceModeSep = { fg = "#F38BA8", bg = "NONE" },
		St_ConfirmMode = { fg = "#11111B", bg = "#94E2D5", bold = true },
		St_ConfirmModeSep = { fg = "#94E2D5", bg = "NONE" },
		St_SelectMode = { fg = "#11111B", bg = "#89B4FA", bold = true },
		St_SelectModeSep = { fg = "#89B4FA", bg = "NONE" },

		St_file_icon = { fg = "#89DCEB", bg = "#24273A", bold = true },
		St_file_text = { fg = "#CDD6F4", bg = "#24273A", bold = true },
		St_file_sep = { fg = "#24273A", bg = "NONE" },

		St_gitBranch = { fg = "#89B4FA", bg = "#24273A", bold = true },
		St_gitAdd = { fg = "#A6E3A1", bg = "#24273A", bold = true },
		St_gitChange = { fg = "#94E2D5", bg = "#24273A", bold = true },
		St_gitDelete = { fg = "#F38BA8", bg = "#24273A", bold = true },
		St_gitBg = { bg = "#24273A" },
		St_gitSep = { fg = "#24273A", bg = "NONE" },

		St_diagErr = { fg = "#F38BA8", bg = "#24273A", bold = true },
		St_diagWarn = { fg = "#94E2D5", bg = "#24273A", bold = true },
		St_diagInfo = { fg = "#89DCEB", bg = "#24273A", bold = true },
		St_diagHint = { fg = "#CBA6F7", bg = "#24273A", bold = true },
		St_diagBg = { bg = "#24273A" },
		St_diagSep = { fg = "#24273A", bg = "NONE" },

		St_lspIcon = { fg = "#89DCEB", bg = "#24273A", bold = true },
		St_lspBg = { fg = "#BAC2DE", bg = "#24273A", bold = true },
		St_lspSep = { fg = "#24273A", bg = "NONE" },

		St_cwd_icon = { fg = "#A6E3A1", bg = "#24273A", bold = true },
		St_cwd_text = { fg = "#CDD6F4", bg = "#24273A", bold = true },
		St_cwd_sep = { fg = "#24273A", bg = "NONE" },

		St_infoBg = { fg = "#A6ADC8", bg = "#24273A", bold = true },
		St_infoSep = { fg = "#24273A", bg = "NONE" },

		St_pos_sep = { fg = "#A6E3A1", bg = "NONE" },
		St_pos_icon = { fg = "#11111B", bg = "#A6E3A1", bold = true },
		St_pos_text = { fg = "#A6E3A1", bg = "#24273A", bold = true },
	},

	hl_override = {
		-- Gradient / Rainbow Indent Guides
		RainbowRed = { fg = "#F38BA8" },
		RainbowPeach = { fg = "#FAB387" },
		RainbowYellow = { fg = "#F9E2AF" },
		RainbowGreen = { fg = "#A6E3A1" },
		RainbowSapphire = { fg = "#74C7EC" },
		RainbowBlue = { fg = "#89B4FA" },
		RainbowMauve = { fg = "#CBA6F7" },
		IblScope = { fg = "#CBA6F7", bold = true },

		-- Pastel File & Folder Icons (Soft Green & Blue tones, NO yellow)
		DevIconTsx = { fg = "#89DCEB", bold = true },
		DevIconTSX = { fg = "#89DCEB", bold = true },
		DevIconTypeScriptReact = { fg = "#89DCEB", bold = true },
		DevIconTs = { fg = "#89B4FA", bold = true },
		DevIconts = { fg = "#89B4FA", bold = true },
		DevIconTypeScript = { fg = "#89B4FA", bold = true },
		DevIconJsx = { fg = "#89DCEB", bold = true },
		DevIconJSX = { fg = "#89DCEB", bold = true },
		DevIconJs = { fg = "#A6E3A1", bold = true },
		DevIconjs = { fg = "#A6E3A1", bold = true },
		DevIconJavaScript = { fg = "#A6E3A1", bold = true },
		DevIconJson = { fg = "#94E2D5", bold = true },
		DevIconjson = { fg = "#94E2D5", bold = true },
		DevIconHtml = { fg = "#74C7EC", bold = true },
		DevIconhtml = { fg = "#74C7EC", bold = true },
		DevIconCss = { fg = "#89B4FA", bold = true },
		DevIconcss = { fg = "#89B4FA", bold = true },
		DevIconScss = { fg = "#B4BEFE", bold = true },
		DevIconscss = { fg = "#B4BEFE", bold = true },
		DevIconLua = { fg = "#89B4FA", bold = true },
		DevIconlua = { fg = "#89B4FA", bold = true },
		DevIconRust = { fg = "#74C7EC", bold = true },
		DevIconrust = { fg = "#74C7EC", bold = true },
		DevIconrs = { fg = "#74C7EC", bold = true },
		DevIconMd = { fg = "#CBA6F7", bold = true },
		DevIconmd = { fg = "#CBA6F7", bold = true },
		DevIconMarkdown = { fg = "#CBA6F7", bold = true },
		DevIconSh = { fg = "#A6E3A1", bold = true },
		DevIconsh = { fg = "#A6E3A1", bold = true },
		DevIconBash = { fg = "#A6E3A1", bold = true },
		DevIconZsh = { fg = "#A6E3A1", bold = true },
		DevIconFish = { fg = "#89DCEB", bold = true },
		DevIconDefault = { fg = "#BAC2DE", bold = true },

		-- Folders: Soft Pastel Mint & Blue (NO yellow)
		NvimTreeFolderIcon = { fg = "#A6E3A1" },
		NvimTreeOpenedFolderIcon = { fg = "#89DCEB" },
		NvimTreeFolderName = { fg = "#CDD6F4" },
		NvimTreeOpenedFolderName = { fg = "#89B4FA", bold = true },
		NvimTreeEmptyFolderName = { fg = "#6C7086" },
		NvimTreeGitDirty = { fg = "#F38BA8", bold = true },
		NvimTreeGitNew = { fg = "#A6E3A1", bold = true },

		-- Soft Pastel Statusline Highlights (Rounded Dashboard Pills)
		St_NormalMode = { fg = "#11111B", bg = "#89B4FA", bold = true },
		St_NormalModeSep = { fg = "#89B4FA", bg = "NONE" },
		St_InsertMode = { fg = "#11111B", bg = "#A6E3A1", bold = true },
		St_InsertModeSep = { fg = "#A6E3A1", bg = "NONE" },
		St_VisualMode = { fg = "#11111B", bg = "#CBA6F7", bold = true },
		St_VisualModeSep = { fg = "#CBA6F7", bg = "NONE" },
		St_CommandMode = { fg = "#11111B", bg = "#94E2D5", bold = true },
		St_CommandModeSep = { fg = "#94E2D5", bg = "NONE" },
		St_TerminalMode = { fg = "#11111B", bg = "#89DCEB", bold = true },
		St_TerminalModeSep = { fg = "#89DCEB", bg = "NONE" },
		St_NTerminalMode = { fg = "#11111B", bg = "#74C7EC", bold = true },
		St_NTerminalModeSep = { fg = "#74C7EC", bg = "NONE" },
		St_ReplaceMode = { fg = "#11111B", bg = "#F38BA8", bold = true },
		St_ReplaceModeSep = { fg = "#F38BA8", bg = "NONE" },
		St_ConfirmMode = { fg = "#11111B", bg = "#94E2D5", bold = true },
		St_ConfirmModeSep = { fg = "#94E2D5", bg = "NONE" },
		St_SelectMode = { fg = "#11111B", bg = "#89B4FA", bold = true },
		St_SelectModeSep = { fg = "#89B4FA", bg = "NONE" },

		St_file_icon = { fg = "#89DCEB", bg = "#24273A", bold = true },
		St_file_text = { fg = "#CDD6F4", bg = "#24273A", bold = true },
		St_file_sep = { fg = "#24273A", bg = "NONE" },

		St_gitBranch = { fg = "#89B4FA", bg = "#24273A", bold = true },
		St_gitAdd = { fg = "#A6E3A1", bg = "#24273A", bold = true },
		St_gitChange = { fg = "#94E2D5", bg = "#24273A", bold = true },
		St_gitDelete = { fg = "#F38BA8", bg = "#24273A", bold = true },
		St_gitBg = { bg = "#24273A" },
		St_gitSep = { fg = "#24273A", bg = "NONE" },

		St_diagErr = { fg = "#F38BA8", bg = "#24273A", bold = true },
		St_diagWarn = { fg = "#94E2D5", bg = "#24273A", bold = true },
		St_diagInfo = { fg = "#89DCEB", bg = "#24273A", bold = true },
		St_diagHint = { fg = "#CBA6F7", bg = "#24273A", bold = true },
		St_diagBg = { bg = "#24273A" },
		St_diagSep = { fg = "#24273A", bg = "NONE" },

		St_lspIcon = { fg = "#89DCEB", bg = "#24273A", bold = true },
		St_lspBg = { fg = "#BAC2DE", bg = "#24273A", bold = true },
		St_lspSep = { fg = "#24273A", bg = "NONE" },

		St_cwd_icon = { fg = "#A6E3A1", bg = "#24273A", bold = true },
		St_cwd_text = { fg = "#CDD6F4", bg = "#24273A", bold = true },
		St_cwd_sep = { fg = "#24273A", bg = "NONE" },

		St_infoBg = { fg = "#A6ADC8", bg = "#24273A", bold = true },
		St_infoSep = { fg = "#24273A", bg = "NONE" },

		St_pos_sep = { fg = "#A6E3A1", bg = "NONE" },
		St_pos_icon = { fg = "#11111B", bg = "#A6E3A1", bold = true },
		St_pos_text = { fg = "#A6E3A1", bg = "#24273A", bold = true },

		-- Keywords (import, export, from, return, const, use, pub fn)
		["@keyword"] = { fg = "#CBA6F7", bold = true },
		["@keyword.import"] = { fg = "#CBA6F7", bold = true },
		["@keyword.export"] = { fg = "#CBA6F7", bold = true },
		["@keyword.return"] = { fg = "#CBA6F7", bold = true },
		["@keyword.function"] = { fg = "#CBA6F7", bold = true },

		-- Functions & Calls (hello_world, useCore, to_string)
		["@function"] = { fg = "#89B4FA", bold = true },
		["@function.call"] = { fg = "#89B4FA", bold = true },
		["@function.method"] = { fg = "#89B4FA" },
		["@function.method.call"] = { fg = "#89B4FA" },

		-- Types, Classes & React Components (<Button>, <Cpu>, <Footer>, <Header>, String, FC, React)
		Type = { fg = "#F9E2AF", bold = true },
		["@type"] = { fg = "#F9E2AF", bold = true },
		["@type.builtin"] = { fg = "#F9E2AF", bold = true },
		["@constructor"] = { fg = "#F9E2AF", bold = true },

		-- React Custom Components in TSX/JSX (<Button>, <Cpu>, etc.)
		["@tag"] = { fg = "#F9E2AF", bold = true },

		-- HTML Native Elements (footer, div, span, header, p, a, input, button)
		["@tag.builtin"] = { fg = "#F38BA8" },

		-- HTML / JSX Attributes (className, id, onClick, href)
		["@tag.attribute"] = { fg = "#FAB387" },

		-- Tag Brackets (<, >, </, />)
		["@tag.delimiter"] = { fg = "#94E2D5" },

		-- Strings ("flex items-center", "Hello, World!")
		["@string"] = { fg = "#A6E3A1" },

		-- Object properties & JSON keys (dependencies, isReady, status)
		["@property"] = { fg = "#89DCEB" },

		-- Variables & Identifiers
		["@variable"] = { fg = "#CDD6F4" },
		["@variable.parameter"] = { fg = "#F5C2E7" },
		["@constant"] = { fg = "#FAB387" },
		["@module"] = { fg = "#B4BEFE" },

		-- Brackets & Delimiters
		["@punctuation.bracket"] = { fg = "#BAC2DE" },
		["@punctuation.delimiter"] = { fg = "#9399B2" },
		["@punctuation.special"] = { fg = "#94E2D5" },

		-- Top list of files (tabufline):
		-- Focused tab: crisp neon emerald text on dark pill
		TbBufOn = { fg = "#A6E3A1", bg = "#313244", bold = true },
		TbBufOnClose = { fg = "#F38BA8", bg = "#313244" },
		TbBufOnModified = { fg = "#F9E2AF", bg = "#313244" },

		-- Unfocused tabs: clean high-contrast silver-white
		TbBufOff = { fg = "#CDD6F4", bg = "NONE" },
		TbBufOffClose = { fg = "#6C7086", bg = "NONE" },
		TbBufOffModified = { fg = "#FAB387", bg = "NONE" },

		-- Tabline fill
		TbFill = { bg = "NONE" },
		Tabline = { bg = "NONE" },
		TbLineThemeToggleBtn = { bg = "#313244", fg = "#CDD6F4" },
		TbCloseAllBufsBtn = { bg = "#313244", fg = "#F38BA8" },
	},
}

M.ui = {
	statusline = {
		theme = "default",
		separator_style = "round",
		order = { "pad_left", "mode", "file", "git", "%=", "diagnostics", "lsp", "cwd", "cursor", "pad_right" },
		modules = {
			pad_left = function()
				return "%#StatusLine#  "
			end,
			pad_right = function()
				return "%#StatusLine#  "
			end,
			mode = function()
				local utils = require("nvchad.stl.utils")
				if not utils.is_activewin() then
					return ""
				end
				local modes = utils.modes
				local m = vim.api.nvim_get_mode().mode
				local info = modes[m] or { "NORMAL", "Normal" }
				local name = info[2]
				return "%#St_" .. name .. "ModeSep#%#St_" .. name .. "Mode#  " .. info[1] .. " %#St_" .. name .. "ModeSep# "
			end,
			file = function()
				local utils = require("nvchad.stl.utils")
				local x = utils.file()
				local buf = utils.stbufnr()
				local modified = vim.bo[buf].modified and " %#St_gitAdd#●%#St_file_text#" or ""
				local readonly = vim.bo[buf].readonly and " %#St_diagErr#%#St_file_text#" or ""
				return "%#St_file_sep#%#St_file_icon#" .. x[1] .. " %#St_file_text#" .. x[2] .. modified .. readonly .. " %#St_file_sep# "
			end,
			git = function()
				local utils = require("nvchad.stl.utils")
				local buf = utils.stbufnr()
				local git_status = vim.b[buf].gitsigns_status_dict
				if not git_status or not git_status.head then
					return ""
				end
				local added = (git_status.added and git_status.added > 0) and ("%#St_gitAdd#  " .. git_status.added) or ""
				local changed = (git_status.changed and git_status.changed > 0) and ("%#St_gitChange#  " .. git_status.changed) or ""
				local removed = (git_status.removed and git_status.removed > 0) and ("%#St_gitDelete#  " .. git_status.removed) or ""
				local branch = "%#St_gitBranch# " .. git_status.head .. " "
				return "%#St_gitSep#%#St_gitBg#" .. branch .. added .. changed .. removed .. "%#St_gitSep# "
			end,
			diagnostics = function()
				local utils = require("nvchad.stl.utils")
				local buf = utils.stbufnr()
				local err = #vim.diagnostic.get(buf, { severity = vim.diagnostic.severity.ERROR })
				local warn = #vim.diagnostic.get(buf, { severity = vim.diagnostic.severity.WARN })
				local info = #vim.diagnostic.get(buf, { severity = vim.diagnostic.severity.INFO })
				local hints = #vim.diagnostic.get(buf, { severity = vim.diagnostic.severity.HINT })

				local str = ""
				if err > 0 then str = str .. "%#St_diagErr#  " .. err .. " " end
				if warn > 0 then str = str .. "%#St_diagWarn#  " .. warn .. " " end
				if info > 0 then str = str .. "%#St_diagInfo# 󰋼 " .. info .. " " end
				if hints > 0 then str = str .. "%#St_diagHint# 󰛩 " .. hints .. " " end

				if str ~= "" then
					return "%#St_diagSep#%#St_diagBg#" .. str .. "%#St_diagSep# "
				end
				return ""
			end,
			lsp = function()
				local utils = require("nvchad.stl.utils")
				local buf = utils.stbufnr()
				local clients = {}
				for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
					table.insert(clients, client.name)
				end
				if #clients == 0 then
					return ""
				end
				local client_str = table.concat(clients, ", ")
				return "%#St_lspSep#%#St_lspIcon#  %#St_lspBg# " .. client_str .. " %#St_lspSep# "
			end,
			cwd = function()
				local name = vim.uv.cwd()
				name = name:match("([^/\\]+)[/\\]*$") or name
				return "%#St_cwd_sep#%#St_cwd_icon# 󰉋 %#St_cwd_text# " .. name .. " %#St_cwd_sep# "
			end,
			cursor = function()
				local cur = vim.api.nvim_win_get_cursor(0)
				local total = math.max(1, vim.api.nvim_buf_line_count(0))
				local percent = math.floor((cur[1] / total) * 100)
				return "%#St_pos_sep#%#St_pos_icon# 󰉖 %#St_pos_text# " .. cur[1] .. ":" .. cur[2] .. " [" .. percent .. "%%] %#St_pos_sep#"
			end,
		},
	},
}

return M
