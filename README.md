# Supercharge Your Windows Terminal: WSL2 + Oh My Zsh + Powerlevel10k

The same dev terminal setup from the popular macOS guide — rebuilt for **Windows 10/11** on an HP EliteBook (or any Windows PC).

**Time to complete:** 20–30 minutes  
**Skill level:** Beginner to Advanced  
**What you'll get:** Split panes, git status in prompt, smart autosuggestions, syntax highlighting, and fast directory jumping.

---

## What You're Installing

| macOS Guide       | Windows Equivalent          |
|-------------------|-----------------------------|
| iTerm2            | Windows Terminal            |
| Homebrew          | `apt` inside WSL2           |
| Zsh               | Zsh (via WSL2 Ubuntu)       |
| Oh My Zsh         | Oh My Zsh (identical)       |
| Powerlevel10k     | Powerlevel10k (identical)   |
| All plugins       | All plugins (identical)     |

---

## Part 1 — Windows Setup (do this first, in Windows)

### Step 1: Install Windows Terminal

1. Open the **Microsoft Store**
2. Search for **Windows Terminal**
3. Click **Install**

> Windows Terminal gives you tabs, split panes, and full customization — the iTerm2 of Windows.

### Step 2: Enable WSL2

Open **PowerShell as Administrator** (right-click Start → Windows PowerShell (Admin)) and run:

```powershell
wsl --install
```

This installs WSL2 + Ubuntu in one command. **Restart your PC when prompted.**

After restarting, Ubuntu will finish setting up. When it asks, **create a username and password** (this is your Linux account, not your Windows account).

> If you already have WSL1, upgrade it:
> ```powershell
> wsl --set-default-version 2
> wsl --set-version Ubuntu 2
> ```

### Step 3: Install MesloLGS NF Fonts (required for Powerlevel10k)

Download all 4 font files:

- [MesloLGS NF Regular.ttf](https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Regular.ttf)
- [MesloLGS NF Bold.ttf](https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold.ttf)
- [MesloLGS NF Italic.ttf](https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Italic.ttf)
- [MesloLGS NF Bold Italic.ttf](https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold%20Italic.ttf)

Right-click each file → **Install for all users**.

### Step 4: Configure Windows Terminal Font

1. Open Windows Terminal
2. Press `Ctrl + ,` to open Settings
3. Left sidebar → **Profiles** → **Ubuntu**
4. Click **Appearance**
5. Set **Font face** to `MesloLGS NF`
6. Set **Font size** to `12`
7. Click **Save**

---

## Part 2 — Linux Setup (run inside WSL2 Ubuntu)

Open Windows Terminal and click the **Ubuntu** tab (or `Ctrl+Shift+Tab`).

### Quick Setup (automated script)

```bash
# One command does everything
curl -fsSL https://raw.githubusercontent.com/davidugbor/my-project/main/setup.sh | bash
```

> **Tip:** Always review a script before piping to bash. You can read it first:
> ```bash
> curl -fsSL https://raw.githubusercontent.com/davidugbor/my-project/main/setup.sh | less
> ```

### Manual Step-by-Step Setup

If you prefer doing it yourself:

#### Backup existing config
```bash
cp ~/.zshrc ~/.zshrc.backup 2>/dev/null || echo "No existing ~/.zshrc"
```

#### Install Zsh
```bash
sudo apt-get update && sudo apt-get install -y zsh
```

#### Install Oh My Zsh
```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

When asked to make Zsh your default shell, type `Y`.

#### Install Powerlevel10k theme
```bash
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
  ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k
```

Set it in your config:
```bash
sed -i 's/ZSH_THEME="robbyrussell"/ZSH_THEME="powerlevel10k\/powerlevel10k"/' ~/.zshrc
```

#### Install plugins
```bash
# Autosuggestions (fish-like command completion)
git clone https://github.com/zsh-users/zsh-autosuggestions \
  ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions

# Syntax highlighting (colors valid/invalid commands as you type)
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git \
  ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting

# Autojump (jump to directories by partial name)
sudo apt-get install -y autojump
```

#### Enable plugins in .zshrc
Open your config file:
```bash
nano ~/.zshrc
```

Find the `plugins=(git)` line and replace it with:
```zsh
plugins=(
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
    autojump
)
```

Save with `Ctrl+O`, exit with `Ctrl+X`.

#### Set Zsh as default shell
```bash
chsh -s $(which zsh)
```

#### Reload config
```bash
source ~/.zshrc
```

---

## Part 3 — Configure Powerlevel10k

Close and reopen Windows Terminal. The **Powerlevel10k configuration wizard** will launch automatically.

Follow the prompts — here are the recommended choices:

| Question | Recommended Answer |
|----------|--------------------|
| Prompt Style | Classic |
| Character Set | Unicode |
| Prompt Color | Dark |
| Show current time | 12-hour |
| Prompt Separators | Angled |
| Prompt Heads | Sharp |
| Prompt Tails | Flat |
| Prompt Height | Two lines |
| Prompt Connection | Dotted |
| Prompt Frame | No frame |
| Transient Prompt | Yes |
| Instant Prompt | Verbose |

If the wizard doesn't start automatically:
```bash
p10k configure
```

---

## Shortcuts You Now Have

| Shortcut | Action |
|----------|--------|
| `Ctrl + R` | Fuzzy search command history |
| `j dirname` | Jump to a previously visited directory |
| `→` (right arrow) | Accept autosuggestion |
| `Alt + →` | Accept one word of autosuggestion |
| `Ctrl + Shift + T` | New Windows Terminal tab |
| `Alt + Shift + D` | Split pane (Windows Terminal) |
| `Alt + ←/→/↑/↓` | Navigate between panes |
| `gs` | Git status (Oh My Zsh shortcut) |
| `gaa` | Git add all |
| `gcmsg "msg"` | Git commit with message |
| `take dirname` | Create directory and cd into it |

---

## Verification

After setup, verify everything is working:

```bash
# Check Zsh version
zsh --version

# Check Oh My Zsh
echo $ZSH_VERSION

# Check active theme
echo $ZSH_THEME

# Check loaded plugins
echo $plugins

# Test autojump
j --version
```

---

## Troubleshooting

**Prompt looks broken / weird symbols**
→ The font isn't set correctly in Windows Terminal. Go back to Part 1 Step 4 and make sure you selected `MesloLGS NF`.

**Powerlevel10k wizard didn't start**
→ Run `p10k configure` manually.

**Plugin not working**
→ Check it was cloned correctly:
```bash
ls ~/.oh-my-zsh/custom/plugins/
```
Then check your `~/.zshrc` has it listed in the `plugins=(...)` block.

**`chsh` didn't change my shell**
→ Log out of Ubuntu and back in, or restart Windows Terminal.

**Oh My Zsh install failed**
→ Make sure `curl` and `git` are installed:
```bash
sudo apt-get install -y curl git
```

**How to undo everything**
```bash
# Uninstall Oh My Zsh
uninstall_oh_my_zsh

# Restore original config
cp ~/.zshrc.backup ~/.zshrc

# Change back to bash
chsh -s $(which bash)
```

---

## Optional Extras

### Better ls with colors (eza)
```bash
sudo apt-get install -y eza
echo 'alias ls="eza --icons"' >> ~/.zshrc
echo 'alias ll="eza -la --icons"' >> ~/.zshrc
```

### Fuzzy finder (fzf) — powers Ctrl+R history search
```bash
sudo apt-get install -y fzf
```
Then add to `~/.zshrc`:
```zsh
[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ] && \
  source /usr/share/doc/fzf/examples/key-bindings.zsh
```

### Better cat (bat)
```bash
sudo apt-get install -y bat
echo 'alias cat="batcat"' >> ~/.zshrc
```

---

## Credits

Inspired by the original macOS guide on [dev.to](https://dev.to). Adapted for Windows 11/10 + WSL2.
