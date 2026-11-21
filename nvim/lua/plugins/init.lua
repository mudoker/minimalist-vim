return {
  {
    "lukas-reineke/indent-blankline.nvim",
    opts = function(_, opts)
      local highlight = {
        "RainbowRed",
        "RainbowPeach",
        "RainbowYellow",
        "RainbowGreen",
        "RainbowSapphire",
        "RainbowBlue",
        "RainbowMauve",
      }

      local hooks = require("ibl.hooks")
      hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
        vim.api.nvim_set_hl(0, "RainbowRed", { fg = "#F38BA8" })
        vim.api.nvim_set_hl(0, "RainbowPeach", { fg = "#FAB387" })
        vim.api.nvim_set_hl(0, "RainbowYellow", { fg = "#F9E2AF" })
        vim.api.nvim_set_hl(0, "RainbowGreen", { fg = "#A6E3A1" })
        vim.api.nvim_set_hl(0, "RainbowSapphire", { fg = "#74C7EC" })
        vim.api.nvim_set_hl(0, "RainbowBlue", { fg = "#89B4FA" })
        vim.api.nvim_set_hl(0, "RainbowMauve", { fg = "#CBA6F7" })
        vim.api.nvim_set_hl(0, "IblScope", { fg = "#CBA6F7", bold = true })
      end)

      opts.indent = opts.indent or {}
      opts.indent.char = "│"
      opts.indent.highlight = highlight
      opts.scope = opts.scope or {}
      opts.scope.enabled = true
      opts.scope.char = "│"
      opts.scope.highlight = highlight
      opts.scope.show_start = true
      opts.scope.show_end = false
      return opts
    end,
  },
  {
    "nvim-tree/nvim-web-devicons",
    opts = function(_, opts)
      pcall(function()
        dofile(vim.g.base46_cache .. "devicons")
      end)
      local pastel_icons = {
        tsx = { icon = "", color = "#89DCEB", cterm_color = "117", name = "Tsx" },
        ts = { icon = "󰛦", color = "#89B4FA", cterm_color = "111", name = "Ts" },
        jsx = { icon = "", color = "#89DCEB", cterm_color = "117", name = "Jsx" },
        js = { icon = "󰌞", color = "#A6E3A1", cterm_color = "150", name = "Js" },
        json = { icon = "", color = "#94E2D5", cterm_color = "116", name = "Json" },
        css = { icon = "", color = "#89B4FA", cterm_color = "111", name = "Css" },
        scss = { icon = "", color = "#B4BEFE", cterm_color = "147", name = "Scss" },
        html = { icon = "", color = "#74C7EC", cterm_color = "117", name = "Html" },
        rs = { icon = "", color = "#74C7EC", cterm_color = "117", name = "Rust" },
        lock = { icon = "󰌾", color = "#F38BA8", cterm_color = "211", name = "Lock" },
        md = { icon = "", color = "#CBA6F7", cterm_color = "183", name = "Md" },
        lua = { icon = "", color = "#89B4FA", cterm_color = "111", name = "Lua" },
        toml = { icon = "", color = "#94E2D5", cterm_color = "116", name = "Toml" },
        yaml = { icon = "", color = "#B4BEFE", cterm_color = "147", name = "Yaml" },
        yml = { icon = "", color = "#B4BEFE", cterm_color = "147", name = "Yml" },
        svg = { icon = "󰜡", color = "#A6E3A1", cterm_color = "150", name = "Svg" },
        png = { icon = "󰋩", color = "#89DCEB", cterm_color = "117", name = "Png" },
        jpg = { icon = "󰋩", color = "#89DCEB", cterm_color = "117", name = "Jpg" },
        jpeg = { icon = "󰋩", color = "#89DCEB", cterm_color = "117", name = "Jpeg" },
        sh = { icon = "", color = "#A6E3A1", cterm_color = "150", name = "Sh" },
        bash = { icon = "", color = "#A6E3A1", cterm_color = "150", name = "Bash" },
        zsh = { icon = "", color = "#A6E3A1", cterm_color = "150", name = "Zsh" },
        fish = { icon = "󰈺", color = "#89DCEB", cterm_color = "117", name = "Fish" },
        default_icon = { icon = "󰈚", color = "#CDD6F4", name = "Default" },
      }
      opts.override = vim.tbl_deep_extend("force", opts.override or {}, pastel_icons)
      opts.color_icons = true
      opts.default = true

      -- Guarantee soft pastel colors (green/blue tones, NO yellow)
      local hl_defs = {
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
        DevIconJson = { fg = "#94E2D5", bold = true },
        DevIconjson = { fg = "#94E2D5", bold = true },
        DevIconCss = { fg = "#89B4FA", bold = true },
        DevIconcss = { fg = "#89B4FA", bold = true },
        DevIconScss = { fg = "#B4BEFE", bold = true },
        DevIconscss = { fg = "#B4BEFE", bold = true },
        DevIconHtml = { fg = "#74C7EC", bold = true },
        DevIconhtml = { fg = "#74C7EC", bold = true },
        DevIconRust = { fg = "#74C7EC", bold = true },
        DevIconrust = { fg = "#74C7EC", bold = true },
        DevIconMd = { fg = "#CBA6F7", bold = true },
        DevIconLua = { fg = "#89B4FA", bold = true },
        DevIconSh = { fg = "#A6E3A1", bold = true },
        DevIconDefault = { fg = "#CDD6F4", bold = true },
        NvimTreeFolderIcon = { fg = "#A6E3A1" },
        NvimTreeOpenedFolderIcon = { fg = "#89DCEB" },
        NvimTreeFolderName = { fg = "#CDD6F4" },
        NvimTreeOpenedFolderName = { fg = "#89B4FA", bold = true },
        NvimTreeGitDirty = { fg = "#F38BA8", bold = true },
        NvimTreeGitNew = { fg = "#A6E3A1", bold = true },
      }
      for group, def in pairs(hl_defs) do
        vim.api.nvim_set_hl(0, group, def)
      end

      return opts
    end,
  },
  {
    "nvim-tree/nvim-tree.lua",
    opts = {
      view = {
        width = 36,
      },
      renderer = {
        highlight_git = true,
        highlight_opened_files = "name",
      },
    },
  },
  {
    "stevearc/conform.nvim",
    event = "BufWritePre", -- auto-format and organize imports on save
    opts = require "configs.conform",
  },  
  {
    "hrsh7th/nvim-cmp",
    opts = function(_, opts)
      local cmp = require("cmp")

      -- Highly optimized completion performance (stops typing stutter and lag)
      opts.performance = {
        debounce = 60,
        throttle = 30,
        fetching_timeout = 200,
        confirm_resolve_timeout = 80,
        async_budget = 1,
        max_view_entries = 12,
      }

      -- Prioritize LSP completion and avoid buffer keyword clutter
      opts.sources = {
        { name = "nvim_lsp", priority = 1000, max_item_count = 15 },
        { name = "luasnip", priority = 750, max_item_count = 5 },
        { name = "async_path", priority = 400, max_item_count = 8 },
        { name = "nvim_lua", priority = 300, max_item_count = 5 },
        {
          name = "buffer",
          priority = 200,
          keyword_length = 4,
          max_item_count = 4,
          option = {
            get_bufnrs = function()
              return { vim.api.nvim_get_current_buf() }
            end,
          },
        },
      }

      -- Smart sorting: exact matches, recent imports, and local project symbols first
      opts.sorting = {
        priority_weight = 2,
        comparators = {
          cmp.config.compare.offset,
          cmp.config.compare.exact,
          cmp.config.compare.score,
          cmp.config.compare.recently_used,
          cmp.config.compare.locality,
          cmp.config.compare.kind,
          cmp.config.compare.sort_text,
          cmp.config.compare.length,
          cmp.config.compare.order,
        },
      }

      -- Clean & readable import path / package origin in completion menu
      local format_original = opts.formatting and opts.formatting.format
      opts.formatting = opts.formatting or {}
      opts.formatting.format = function(entry, item)
        if format_original then
          item = format_original(entry, item)
        end
        local detail = entry.completion_item and entry.completion_item.detail
        local label_desc = entry.completion_item and entry.completion_item.labelDetails and entry.completion_item.labelDetails.description
        local menu_text = detail or label_desc
        if menu_text and menu_text ~= "" then
          menu_text = menu_text:gsub('^Add import from%s*"?', "")
          menu_text = menu_text:gsub('^Auto import from%s*"?', "")
          menu_text = menu_text:gsub('"?$', "")
          item.menu = "[" .. menu_text .. "]"
        else
          item.menu = ({
            nvim_lsp = "[LSP]",
            luasnip = "[Snippet]",
            buffer = "[Buffer]",
            nvim_lua = "[Lua]",
            async_path = "[Path]",
          })[entry.source.name] or ""
        end
        return item
      end

      -- Inject Copilot intercept straight into the Intellisense keymaps
      opts.mapping = vim.tbl_deep_extend("force", opts.mapping or {}, {
        ["<CR>"] = cmp.mapping.confirm({
          behavior = cmp.ConfirmBehavior.Insert,
          select = true,
        }),
        ["<C-y>"] = cmp.mapping.confirm({
          behavior = cmp.ConfirmBehavior.Insert,
          select = true,
        }),
        ["<C-f>"] = cmp.mapping(function(fallback)
          local copilot_keys = vim.fn["copilot#Accept"]()
          if copilot_keys ~= "" then
            -- If an AI suggestion exists, clear the Intellisense menu and accept the AI text
            cmp.close()
            vim.api.nvim_feedkeys(copilot_keys, "i", true)
          else
            -- Otherwise, let NvChad do whatever it normally does with C-f
            fallback()
          end
        end, { "i", "s" }),
      })

      return opts
    end,
  },
  {
    "github/copilot.vim",
    event = "InsertEnter",
    init = function()
      -- 1. Unset the default Tab mapping strictly at startup
      vim.g.copilot_no_tab_map = true
      vim.g.copilot_assume_mapped = true
      -- 2. Tell Copilot NEVER to fallback to a newline if no suggestion exists
      vim.g.copilot_tab_fallback = ""
    end,
    config = function()
      -- 3. Use Ctrl + f to accept suggestions cleanly
      vim.keymap.set("i", "<C-f>", function()
        local copilot_keys = vim.fn["copilot#Accept"]()
        if copilot_keys ~= "" then
          vim.api.nvim_feedkeys(copilot_keys, "i", true)
        end
      end, { desc = "Copilot Accept Inline", silent = true })
    end,
  },

  {
    "kdheepak/lazygit.nvim",
    cmd = {
      "LazyGit",
      "LazyGitConfig",
      "LazyGitCurrentFile",
      "LazyGitFilter",
    },
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
  },

  {
    "okuuva/auto-save.nvim",
    cmd = "ASToggle",
    event = { "InsertLeave", "BufLeave", "FocusLost" },
    opts = {
      enabled = true,
      trigger_events = {
        immediate_save = { "BufLeave", "FocusLost" },
        defer_save = { "InsertLeave" }, -- Only save when finishing an edit session; avoids thrashing formatters/disk while navigating
        cancel_deferred_save = { "InsertEnter" },
      },
      debounce_delay = 1000,
      callbacks = {
        after_saving = function()
          vim.api.nvim_set_option_value("modified", false, { buf = 0 })
        end,
      },
    },
  },

  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  {
    "williamboman/mason-lspconfig.nvim",
    event = "VeryLazy",
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      ensure_installed = {
        "lua_ls",
        "gopls",
        "clangd",
        "ts_ls",
        "tailwindcss",
        "taplo",
      },
      automatic_enable = {
        exclude = { "tsgo" },
      },
    },
  },

  -- test new blink
  -- { import = "nvchad.blink.lazyspec" },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "vim", "lua", "vimdoc",
        "html", "css", "c", "cpp", "go", "arduino",
        "javascript", "typescript", "tsx", "json",
        "rust", "toml", "ron",
      },
      highlight = {
        enable = true,
        use_languagetree = true,
        disable = function(lang, buf)
          local max_filesize = 150 * 1024 -- 150 KB
          local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))
          if ok and stats and stats.size > max_filesize then
            return true
          end
        end,
      },
      indent = {
        enable = true,
      },
    },
    config = function(_, opts)
      pcall(function()
        dofile(vim.g.base46_cache .. "syntax")
        dofile(vim.g.base46_cache .. "treesitter")
      end)
      require("nvim-treesitter").setup(opts)

      -- Auto install missing parsers from ensure_installed
      local ts = require("nvim-treesitter")
      local installed = ts.get_installed()
      local installed_set = {}
      for _, lang in ipairs(installed) do
        installed_set[lang] = true
      end
      local to_install = {}
      for _, lang in ipairs(opts.ensure_installed or {}) do
        if not installed_set[lang] then
          table.insert(to_install, lang)
        end
      end
      if #to_install > 0 then
        require("nvim-treesitter.install").install(to_install)
      end
    end,
  },

  {
    "windwp/nvim-autopairs",
    opts = {
      check_ts = true,
      ts_config = {
        lua = { "string" },
        javascript = { "template_string" },
        typescriptreact = { "template_string" },
      },
    },
  },

  {
    "windwp/nvim-ts-autotag",
    event = { "BufReadPre", "BufNewFile", "InsertEnter" },
    opts = {
      opts = {
        enable_close = true,
        enable_rename = true,
        enable_close_on_slash = false,
      },
      per_filetype = {
        ["typescriptreact"] = {
          enable_close = true,
        },
        ["javascriptreact"] = {
          enable_close = true,
        },
        ["html"] = {
          enable_close = true,
        },
      },
    },
  },

  {
    "mrcjkb/rustaceanvim",
    version = "^9",
    lazy = false,
    init = function()
      require "configs.rustaceanvim"
    end,
  },

  {
    "saecki/crates.nvim",
    event = { "BufRead Cargo.toml" },
    opts = {
      lsp = {
        enabled = true,
        actions = true,
        completion = true,
        hover = true,
      },
    },
  },

  {
    "mfussenegger/nvim-dap",
    cmd = { "DapToggleBreakpoint", "DapContinue" },
    config = function()
      local map = vim.keymap.set
      map("n", "<leader>db", "<cmd>DapToggleBreakpoint<CR>", { desc = "Debugger: Toggle Breakpoint" })
      map("n", "<leader>dc", "<cmd>DapContinue<CR>", { desc = "Debugger: Continue" })
      map("n", "<leader>do", "<cmd>DapStepOver<CR>", { desc = "Debugger: Step Over" })
      map("n", "<leader>di", "<cmd>DapStepInto<CR>", { desc = "Debugger: Step Into" })
      map("n", "<leader>dt", "<cmd>DapTerminate<CR>", { desc = "Debugger: Terminate" })
    end,
  },
}

