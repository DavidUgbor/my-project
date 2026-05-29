#!/bin/bash
# Windows WSL2 Terminal Setup Script
# Run this INSIDE your WSL2 Ubuntu terminal
# Usage: bash setup.sh

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

info()    { echo -e "${CYAN}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[OK]${NC} $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
error()   { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

echo ""
echo -e "${CYAN}==========================================${NC}"
echo -e "${CYAN}  Windows Terminal Power Setup for WSL2  ${NC}"
echo -e "${CYAN}==========================================${NC}"
echo ""

# ── 1. Backup existing config ────────────────────────────────────────────────
info "Backing up existing configuration..."
cp ~/.zshrc ~/.zshrc.backup 2>/dev/null && warn "Backed up ~/.zshrc to ~/.zshrc.backup" || info "No existing ~/.zshrc to back up"
cp ~/.p10k.zsh ~/.p10k.zsh.backup 2>/dev/null && warn "Backed up ~/.p10k.zsh to ~/.p10k.zsh.backup" || true

# ── 2. Update system packages ────────────────────────────────────────────────
info "Updating package list..."
sudo apt-get update -qq

# ── 3. Install Zsh ───────────────────────────────────────────────────────────
if command -v zsh &>/dev/null; then
  success "Zsh already installed: $(zsh --version)"
else
  info "Installing Zsh..."
  sudo apt-get install -y zsh
  success "Zsh installed"
fi

# ── 4. Install Oh My Zsh ─────────────────────────────────────────────────────
if [ -d "$HOME/.oh-my-zsh" ]; then
  success "Oh My Zsh already installed"
else
  info "Installing Oh My Zsh..."
  RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  success "Oh My Zsh installed"
fi

# ── 5. Install Powerlevel10k theme ───────────────────────────────────────────
P10K_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
if [ -d "$P10K_DIR" ]; then
  success "Powerlevel10k already installed"
else
  info "Installing Powerlevel10k theme..."
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
  success "Powerlevel10k installed"
fi

# Set theme in .zshrc
if grep -q 'ZSH_THEME="robbyrussell"' ~/.zshrc 2>/dev/null; then
  sed -i 's/ZSH_THEME="robbyrussell"/ZSH_THEME="powerlevel10k\/powerlevel10k"/' ~/.zshrc
  success "Theme set to Powerlevel10k"
elif ! grep -q 'powerlevel10k' ~/.zshrc 2>/dev/null; then
  echo 'ZSH_THEME="powerlevel10k/powerlevel10k"' >> ~/.zshrc
  success "Theme set to Powerlevel10k"
else
  success "Powerlevel10k theme already set in .zshrc"
fi

# ── 6. Install plugins ───────────────────────────────────────────────────────
PLUGINS_DIR="${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins"

if [ -d "$PLUGINS_DIR/zsh-autosuggestions" ]; then
  success "zsh-autosuggestions already installed"
else
  info "Installing zsh-autosuggestions..."
  git clone https://github.com/zsh-users/zsh-autosuggestions "$PLUGINS_DIR/zsh-autosuggestions"
  success "zsh-autosuggestions installed"
fi

if [ -d "$PLUGINS_DIR/zsh-syntax-highlighting" ]; then
  success "zsh-syntax-highlighting already installed"
else
  info "Installing zsh-syntax-highlighting..."
  git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$PLUGINS_DIR/zsh-syntax-highlighting"
  success "zsh-syntax-highlighting installed"
fi

if command -v autojump &>/dev/null; then
  success "autojump already installed"
else
  info "Installing autojump..."
  sudo apt-get install -y autojump
  success "autojump installed"
fi

# ── 7. Configure plugins in .zshrc ───────────────────────────────────────────
info "Configuring plugins in .zshrc..."
if grep -q 'zsh-autosuggestions' ~/.zshrc 2>/dev/null; then
  success "Plugins already configured"
else
  sed -i 's/^plugins=(git)/plugins=(\n    git\n    zsh-autosuggestions\n    zsh-syntax-highlighting\n    autojump\n)/' ~/.zshrc
  if ! grep -q 'zsh-autosuggestions' ~/.zshrc; then
    sed -i 's/^plugins=(\(.*\))/plugins=(git zsh-autosuggestions zsh-syntax-highlighting autojump)/' ~/.zshrc
  fi
  success "Plugins configured"
fi

# ── 8. Set Zsh as default shell ──────────────────────────────────────────────
if [ "$SHELL" = "$(which zsh)" ]; then
  success "Zsh is already your default shell"
else
  info "Setting Zsh as default shell..."
  chsh -s "$(which zsh)"
  success "Zsh set as default shell (takes effect on next login)"
fi

# ── 9. MesloLGS NF font notice ───────────────────────────────────────────────
echo ""
echo -e "${YELLOW}==========================================${NC}"
echo -e "${YELLOW}  ACTION REQUIRED: Install Nerd Font      ${NC}"
echo -e "${YELLOW}==========================================${NC}"
echo ""
echo "Powerlevel10k needs a Nerd Font on WINDOWS (not inside WSL)."
echo ""
echo "1. Download all 4 font files from:"
echo "   https://github.com/romkatv/powerlevel10k#meslo-nerd-font-patched-for-powerlevel10k"
echo ""
echo "   Direct links:"
echo "   - MesloLGS NF Regular.ttf"
echo "   - MesloLGS NF Bold.ttf"
echo "   - MesloLGS NF Italic.ttf"
echo "   - MesloLGS NF Bold Italic.ttf"
echo ""
echo "2. Right-click each .ttf file → 'Install for all users'"
echo ""
echo "3. Open Windows Terminal Settings (Ctrl+,)"
echo "   → Profiles → Ubuntu → Appearance"
echo "   → Font face: MesloLGS NF"
echo "   → Font size: 12"
echo ""

# ── 10. Done ─────────────────────────────────────────────────────────────────
echo -e "${GREEN}==========================================${NC}"
echo -e "${GREEN}  Setup complete!                         ${NC}"
echo -e "${GREEN}==========================================${NC}"
echo ""
echo "Next steps:"
echo "  1. Install the MesloLGS NF fonts on Windows (see above)"
echo "  2. Set the font in Windows Terminal settings"
echo "  3. Close and reopen Windows Terminal"
echo "  4. The Powerlevel10k wizard will launch automatically"
echo "     (or run: p10k configure)"
echo ""
echo "Verification commands:"
echo "  zsh --version"
echo "  echo \$ZSH_THEME"
echo "  echo \$plugins"
echo ""
