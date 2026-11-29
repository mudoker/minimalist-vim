# minimalist-vim

A minimalist, high-readability Neovim & classic Vim setup engineered for focus, speed, and modern software development (TypeScript, React, Rust, Go, and low-level systems).

---

## Highlights

- **Pastel Dashboard Statusline**: Rounded modular pill badges (`` ... ``) with dark slate backgrounds, soft pastel blue and mint accents, zero jarring yellow, and generous two-sided edge padding.
- **Soft Pastel DevIcons**: Vibrant yet easy-on-the-eyes pastel mint green (`#A6E3A1`) and soft blue (`#89B4FA`, `#89DCEB`) across all file types, React components, and tree folders.
- **Responsive Reading Layout**: Smart left margin that dynamically scales with wide displays and automatically collapses on compact screens or when sidebars open, keeping the editor naturally positioned without awkward centering.
- **Centered Cursor Scrolling**: Vertically centered cursor (`scrolloff = 999`), centered half-page jumps (`<C-d>`, `<C-u>`), and centered search jumps (`n`, `N`).
- **Rainbow Gradient Indents**: Subtle Catppuccin-themed indent guide scopes.
- **Zero Bottom Waste (`cmdheight = 0`)**: Seamless bottom edge with no wasted command-line rows.
- **Fast Global Exit**: Instant `<leader>qq` (`:qa`) and `<leader>qw` (`:wqa`) without having to manually close window by window.
- **Rust & Systems Tooling**: Built-in `rustaceanvim`, `crates.nvim`, inline diagnostics hover, and DAP debugging.
- **Dual Neovim & Classic Vim Support**: Ships with full Neovim configuration and a standalone `.vimrc` for vanilla Vim environments.

---

## Quick Install (Fresh Machine)

To install on any fresh machine, clone this repository and run the automated installer:

```bash
git clone https://github.com/mudoker/minimalist-vim.git
cd minimalist-vim
chmod +x install.sh
./install.sh
```

### Installation Options

The installer automatically backs up any existing `~/.config/nvim` or `~/.vimrc` before installing.

```bash
# Symlink configurations instead of copying (great for keeping your repo in sync)
./install.sh --link

# Unattended / non-interactive install
./install.sh -y

# Only install Neovim
./install.sh --nvim-only

# Only install classic Vim (.vimrc)
./install.sh --vim-only
```

---

## Directory Structure

```text
minimalist-vim/
├── install.sh              # Automated setup & bootstrap script
├── README.md               # Documentation & keymap guide
├── .gitignore              # Repository clean filter
├── vim/
│   └── .vimrc              # Standalone classic Vim configuration
└── nvim/                   # Complete Neovim configuration (~/.config/nvim)
    ├── init.lua            # Entrypoint & lazy.nvim bootstrap
    ├── lazy-lock.json      # Locked plugin commit hashes
    ├── lua/
    │   ├── options.lua     # Editor options (scrolloff=999, cmdheight=0, wrap)
    │   ├── mappings.lua    # Custom keymaps (<leader>qq, <C-d>, etc.)
    │   ├── autocmds.lua    # Diagnostic popups, cursorhold, auto-read
    │   ├── chadrc.lua      # Theme overrides, pastel highlights, pill statusline
    │   ├── configs/
    │   │   ├── readable_layout.lua # Responsive reading layout
    │   │   ├── term_tabs.lua       # Multi-tab split terminal manager
    │   │   ├── rustaceanvim.lua    # Rust analyzer & codelldb config
    │   │   ├── lspconfig.lua       # Mason & language server settings
    │   │   ├── conform.lua         # Auto-format on save
    │   │   └── lazy.lua            # Plugin manager configuration
    │   └── plugins/
    │       └── init.lua    # Plugin specifications & pastel devicon hooks
    └── after/
        └── ftplugin/
            ├── rust.lua    # Rust keybindings (runnables, hover actions)
            └── toml.lua    # Crates.io dependency management keymaps
```

---

## Keybindings Cheat Sheet

Leader key is mapped to **`Space`** (`<Space>`).

### Navigation & Centering
| Keymap | Action |
| :--- | :--- |
| `<C-d>` | Scroll down half-page (automatically vertically centered) |
| `<C-u>` | Scroll up half-page (automatically vertically centered) |
| `n` / `N` | Jump to next / previous search match (automatically centered) |
| `<leader>qq` | **Fast quit all** (`:qa`) without closing splits panel-by-panel |
| `<leader>qw` | **Fast write & quit all** (`:wqa`) |

### Layout & Focus
| Keymap | Action |
| :--- | :--- |
| `<leader>lr` | Toggle responsive reading margin (smart left gap) |
| `<leader>z` | Toggle zen centered reading mode |
| `<C-n>` | Toggle file explorer (`NvimTree`) |

### Terminal Tabs
| Keymap | Action |
| :--- | :--- |
| `<A-h>n` / `<leader>th` | Create new horizontal terminal tab |
| `<A-H>` | Toggle horizontal terminal window (show / hide) |
| `<A-h>[1-9,0]` / `<A-H>[1-9,0]` | Switch to horizontal tab 1–10 |
| `<A-k>n` / `<A-v>n` / `<leader>tv` | Create new vertical terminal tab |
| `<A-K>` / `<A-V>` | Toggle vertical terminal window (show / hide) |
| `<A-k>[1-9,0]` / `<A-v>[1-9,0]` | Switch to vertical tab 1–10 |

### LSP & Code Intelligence
| Keymap | Action |
| :--- | :--- |
| `K` | Hover symbol documentation / Rust actions |
| `<leader>ca` | Code action |
| `<leader>fm` | Auto-format current buffer via `conform.nvim` |
| `gd` | Go to definition |
| `gr` | Go to references |

### Rust & Cargo (`rustaceanvim` & `crates.nvim`)
| Keymap | Action |
| :--- | :--- |
| `<leader>rr` | Rust Runnables (cargo run / test selector) |
| `<leader>rd` | Rust Debuggables (interactive DAP debugger) |
| `<leader>re` | Explain Rust error under cursor |
| `<leader>rD` | Render borrow-checker diagnostic diagram |
| `<leader>ct` | Toggle `Cargo.toml` dependency versions UI |
| `<leader>cu` | Update crate under cursor in `Cargo.toml` |

---

## Prerequisites

For the best experience on a new machine:
- **Neovim** >= 0.10.0 (recommended)
- **Nerd Font** (e.g. JetBrainsMono Nerd Font)
- **Git** & **Curl**
- Optional: `ripgrep`, `fd`, `node` (for web LSPs), `cargo` (for Rust)

---

## License

MIT © [mudoker](https://github.com/mudoker)
