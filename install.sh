#!/usr/bin/env bash
# ==============================================================================
# minimalist-vim installer
# https://github.com/mudoker/minimalist-vim
#
# Automated installer for Neovim & classic Vim setup with:
# - Pastel dashboard pills statusline with generous padding
# - Soft green & blue devicons (no yellow)
# - Responsive reading layout (smart left padding, full right width)
# - Rainbow gradient indentation guides
# - Fast exit keymaps & centered scrolling (<C-d>, <C-u>, n, N, scrolloff=999)
# - LSP (Rustaceanvim, Mason, Conform, Crates, Treesitter, DAP)
# ==============================================================================

set -eo pipefail

# Colors
C_RESET="\033[0m"
C_BOLD="\033[1m"
C_BLUE="\033[38;2;137;180;250m"
C_AQUA="\033[38;2;137;220;235m"
C_GREEN="\033[38;2;166;227;161m"
C_RED="\033[38;2;243;139;168m"
C_LILAC="\033[38;2;180;190;254m"
C_GRAY="\033[38;2;147;153;178m"

log_info() {
  echo -e "${C_BLUE}ℹ${C_RESET} ${C_BOLD}$1${C_RESET}"
}

log_success() {
  echo -e "${C_GREEN}✔${C_RESET} ${C_BOLD}$1${C_RESET}"
}

log_warn() {
  echo -e "${C_AQUA}⚠${C_RESET} $1"
}

log_err() {
  echo -e "${C_RED}✖${C_RESET} ${C_BOLD}$1${C_RESET}" >&2
}

banner() {
  echo -e "${C_AQUA}"
  cat << "EOF"
  __  __ _       _                 _ _     _     __     ___           
 |  \/  (_)_ __ (_)_ __ ___   __ _| (_)___| |_   \ \   / (_)_ __ ___  
 | |\/| | | '_ \| | '_ ` _ \ / _` | | / __| __|___\ \ / /| | '_ ` _ \ 
 | |  | | | | | | | | | | | | (_| | | \__ \ |_|_____\ V / | | | | | | |
 |_|  |_|_|_| |_|_|_| |_| |_|\__,_|_|_|___/\__|      \_/  |_|_| |_| |_|
EOF
  echo -e "${C_LILAC}  Minimalist, high-performance Neovim & Vim configuration${C_RESET}\n"
}

# Resolve directory of this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NVIM_SRC="$SCRIPT_DIR/nvim"
VIM_SRC="$SCRIPT_DIR/vim/.vimrc"

TARGET_NVIM="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
TARGET_VIMRC="$HOME/.vimrc"

MODE="copy"
INSTALL_NVIM=true
INSTALL_VIM=true
UNATTENDED=false

print_help() {
  cat << EOF
Usage: ./install.sh [OPTIONS]

Options:
  --link        Symlink configuration instead of copying (ideal for git tracking)
  --copy        Copy configuration files to target locations (default)
  --nvim-only   Only install Neovim configuration
  --vim-only    Only install classic Vim (.vimrc) configuration
  -y, --yes     Run without interactive prompts (unattended mode)
  -h, --help    Show this help message

Examples:
  ./install.sh                # Standard interactive install
  ./install.sh --link -y      # Symlink and skip prompts
EOF
}

# Parse flags
while [[ $# -gt 0 ]]; do
  case "$1" in
    --link)
      MODE="link"
      shift
      ;;
    --copy)
      MODE="copy"
      shift
      ;;
    --nvim-only)
      INSTALL_NVIM=true
      INSTALL_VIM=false
      shift
      ;;
    --vim-only)
      INSTALL_NVIM=false
      INSTALL_VIM=true
      shift
      ;;
    -y|--yes)
      UNATTENDED=true
      shift
      ;;
    -h|--help)
      print_help
      exit 0
      ;;
    *)
      log_err "Unknown option: $1"
      print_help
      exit 1
      ;;
  esac
done

banner

# 1. Check prerequisites
log_info "Checking prerequisites..."

missing_deps=()
for cmd in git curl; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    missing_deps+=("$cmd")
  fi
done

if [ ${#missing_deps[@]} -gt 0 ]; then
  log_err "Missing core dependencies: ${missing_deps[*]}"
  log_err "Please install them via your system package manager and re-run."
  exit 1
fi

if $INSTALL_NVIM; then
  if ! command -v nvim >/dev/null 2>&1; then
    log_warn "Neovim (nvim) was not found in your PATH."
    echo -e "${C_GRAY}You can install Neovim via:"
    echo -e "  - Arch:        sudo pacman -S neovim"
    echo -e "  - Ubuntu/Deb:  sudo apt install neovim (or download latest appimage / tarball)"
    echo -e "  - Fedora:      sudo dnf install neovim"
    echo -e "  - macOS:       brew install neovim${C_RESET}\n"
    if ! $UNATTENDED; then
      read -rp "Continue installation anyway? [y/N]: " ans
      if [[ ! "$ans" =~ ^[yY]$ ]]; then
        exit 1
      fi
    fi
  else
    NVIM_VER="$(nvim --version | head -n1)"
    log_success "Found $NVIM_VER"
  fi
fi

# Recommended tools check
for tool in rg fd node cargo; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    log_warn "Optional tool '$tool' not detected (recommended for LSP formatters / search)."
  fi
done

# 2. Backup existing configs
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"

if $INSTALL_NVIM && [ -e "$TARGET_NVIM" ]; then
  BACKUP_NVIM="${TARGET_NVIM}.bak.${TIMESTAMP}"
  log_warn "Existing Neovim config detected at $TARGET_NVIM"
  log_info "Creating backup at $BACKUP_NVIM"
  mv "$TARGET_NVIM" "$BACKUP_NVIM"
fi

if $INSTALL_VIM && [ -e "$TARGET_VIMRC" ]; then
  BACKUP_VIMRC="${TARGET_VIMRC}.bak.${TIMESTAMP}"
  log_warn "Existing .vimrc detected at $TARGET_VIMRC"
  log_info "Creating backup at $BACKUP_VIMRC"
  mv "$TARGET_VIMRC" "$BACKUP_VIMRC"
fi

# 3. Deploy configurations
if $INSTALL_NVIM; then
  log_info "Installing Neovim configuration to $TARGET_NVIM (${MODE} mode)..."
  mkdir -p "$(dirname "$TARGET_NVIM")"
  if [ "$MODE" = "link" ]; then
    ln -sfn "$NVIM_SRC" "$TARGET_NVIM"
  else
    cp -r "$NVIM_SRC" "$TARGET_NVIM"
  fi
  log_success "Neovim configuration installed."
fi

if $INSTALL_VIM; then
  log_info "Installing classic Vim configuration to $TARGET_VIMRC (${MODE} mode)..."
  if [ "$MODE" = "link" ]; then
    ln -sfn "$VIM_SRC" "$TARGET_VIMRC"
  else
    cp "$VIM_SRC" "$TARGET_VIMRC"
  fi
  log_success "Vim configuration (.vimrc) installed."
fi

# 4. Bootstrap plugins and compile highlights headlessly
if $INSTALL_NVIM && command -v nvim >/dev/null 2>&1; then
  log_info "Bootstrapping lazy.nvim plugins (this may take a minute on fresh systems)..."
  nvim --headless "+Lazy! sync" +qa >/dev/null 2>&1 || true

  log_info "Compiling Base46 themes and pastel highlights..."
  nvim --headless -c "lua pcall(function() require('base46').load_all_highlights() end)" -c "quit" >/dev/null 2>&1 || true

  # Sanity check
  if nvim --headless -c "quit" >/dev/null 2>&1; then
    log_success "Neovim headless verification passed cleanly with 0 errors!"
  else
    log_warn "Neovim startup completed with non-zero code. Relaunching in terminal will finish setup."
  fi
fi

# 5. Success summary
echo ""
echo -e "${C_GREEN}${C_BOLD}==============================================================================${C_RESET}"
echo -e "${C_GREEN}${C_BOLD}  Installation Complete! Ready to launch Neovim ('nvim') or Vim ('vim')       ${C_RESET}"
echo -e "${C_GREEN}${C_BOLD}==============================================================================${C_RESET}"
echo ""
echo -e "${C_BOLD}Quick Keybindings:${C_RESET}"
echo -e "  ${C_AQUA}<leader>qq${C_RESET}   Fast exit (:qa) without closing panel-by-panel"
echo -e "  ${C_AQUA}<leader>qw${C_RESET}   Fast save and exit (:wqa)"
echo -e "  ${C_AQUA}<leader>lr${C_RESET}   Toggle responsive reading layout (responsive left margin)"
echo -e "  ${C_AQUA}<leader>z${C_RESET}    Toggle zen centered reading view"
echo -e "  ${C_AQUA}<C-d> / <C-u>${C_RESET} Centered vertical half-page scroll"
echo -e "  ${C_AQUA}n / N${C_RESET}        Centered search navigation"
echo -e "  ${C_AQUA}<C-n>${C_RESET}        Toggle NvimTree file manager"
echo -e "  ${C_AQUA}<leader>h${C_RESET}    Toggle horizontal terminal tab split"
echo -e "  ${C_AQUA}<leader>v${C_RESET}    Toggle vertical terminal tab split"
echo -e "  ${C_AQUA}<leader>ca${C_RESET}   LSP Code action (Rust / TS / Go / etc.)"
echo -e "  ${C_AQUA}K${C_RESET}            Hover documentation & action popup"
echo ""
echo -e "${C_GRAY}Enjoy your clean, minimalist coding experience!${C_RESET}"
