#!/bin/bash
# Windows WSL2 Terminal Setup Script
# Run this INSIDE your WSL2 Ubuntu terminal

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

# ── 0. Ask for sudo upfront and keep it alive ────────────────────────────────
info "This script needs your Ubuntu password once to install packages."
sudo -v
# Keep sudo alive in background
while true; do sudo -n true; sleep 50; kill -0 "$$" || exit; done 2>/dev/null &
SUDO_PID=$!

# ── 1. Backup existing config ────────────────────────────────────────────────
info "Backing up existing configuration..."
cp ~/.zshrc ~/.zshrc.backup 2>/dev/null && warn "Backed up ~/.zshrc" || info "No existing ~/.zshrc to back up"
cp ~/.p10k.zsh ~/.p10k.zsh.backup 2>/dev/null || true

# ── 2. Update system packages ────────────────────────────────────────────────
info "Updating package list (this may take a minute)..."
sudo apt-get update -qq
success "Package list updated"

# ── 3. Install Zsh ───────────────────────────────────────────────────────────
if command -v zsh &>/dev/null; then
  success "Zsh already installed: $(zsh --version)"
else
  info "Installing Zsh..."
  sudo apt-get install -y zsh
  success "Zsh installed"
fi

# ── 4. Install curl and git if missing ───────────────────────────────────────
sudo apt-get install -y curl git 2>/dev/null | grep -v "already" || true

# ── 5. Install Oh My Zsh ─────────────────────────────────────────────────────
if [ -d "$HOME/.oh-my-zsh" ]; then
  success "Oh My Zsh already installed"
else
  info "Installing Oh My Zsh..."
  RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  success "Oh My Zsh installed"
fi

# ── 6. Install Powerlevel10k theme ───────────────────────────────────────────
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
  success "Powerlevel10k theme already set"
fi

# ── 7. Install plugins ───────────────────────────────────────────────────────
PLUGINS_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins"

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

# ── 8. Configure plugins in .zshrc ───────────────────────────────────────────
info "Configuring plugins in .zshrc..."
if grep -q 'zsh-autosuggestions' ~/.zshrc 2>/dev/null; then
  success "Plugins already configured"
else
  sed -i 's/^plugins=(git)/plugins=(git zsh-autosuggestions zsh-syntax-highlighting autojump)/' ~/.zshrc
  if ! grep -q 'zsh-autosuggestions' ~/.zshrc; then
    sed -i 's/^plugins=(\(.*\))/plugins=(git zsh-autosuggestions zsh-syntax-highlighting autojump)/' ~/.zshrc
  fi
  success "Plugins configured"
fi

# ── 9. Set Zsh as default shell ──────────────────────────────────────────────
if [ "$SHELL" = "$(which zsh)" ]; then
  success "Zsh is already your default shell"
else
  info "Setting Zsh as default shell..."
  chsh -s "$(which zsh)"
  success "Zsh set as default shell"
fi

# Kill sudo keepalive
kill $SUDO_PID 2>/dev/null || true

# ── 10. Font notice ──────────────────────────────────────────────────────────
echo ""
echo -e "${YELLOW}==========================================${NC}"
echo -e "${YELLOW}  ACTION REQUIRED: Install Nerd Font      ${NC}"
echo -e "${YELLOW}==========================================${NC}"
echo ""
echo "Download and install these 4 fonts on WINDOWS:"
echo "  https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Regular.ttf"
echo "  https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold.ttf"
echo "  https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Italic.ttf"
echo "  https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold%20Italic.ttf"
echo ""
echo "Right-click each .ttf file -> Install for all users"
echo "Then: Windows Terminal -> Settings -> Ubuntu -> Appearance -> Font: MesloLGS NF"
echo ""

# ── 11. Done ─────────────────────────────────────────────────────────────────
echo -e "${GREEN}==========================================${NC}"
echo -e "${GREEN}  Setup complete!                         ${NC}"
echo -e "${GREEN}==========================================${NC}"
echo ""
echo "Close and reopen Windows Terminal."
echo "The Powerlevel10k wizard will launch automatically."
echo "If not, run: p10k configure"
echo ""
