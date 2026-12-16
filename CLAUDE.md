# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a **chezmoi**-managed dotfiles repository for macOS development environments. Chezmoi uses Go templates to generate configuration files, allowing for environment-specific variations (local vs remote) and automated deployment.

## Key Architecture

### Chezmoi Template System

- **File naming**: Files prefixed with `dot_` become `.` files (e.g., `dot_zshrc.tmpl` → `~/.zshrc`)
- **Templates**: Files ending in `.tmpl` are processed as Go templates
- **Remote detection**: `.chezmoi.toml.tmpl` sets `remote` variable based on environment (Codespaces, SSH, Docker, Kubernetes)
- **Auto-commit**: Disabled. On local machines, `.chezmoi.toml.tmpl` sets `autoCommit = false` and `autoPush = false`; commit and push manually

### Tool Management

- **mise**: Primary version manager (replaces asdf). Configured in `dot_config/mise/config.toml`
  - Manages CLI tools like neovim, node, fzf, ripgrep, zoxide, etc.
  - Uses lockfile and pinning for reproducibility
- **Homebrew**: macOS package manager for GUI apps and some CLI tools
  - Defined in `dot_Brewfile.tmpl`
  - Only applies when `chezmoi.os == "darwin"`
  - Per-machine flags in `.chezmoi.toml.tmpl` (asked at `chezmoi init`): `skipBrew` drops `~/.Brewfile` entirely (Homebrew owned by another user; `./setup` detects this), `skipGuiApps` drops only the GUI casks
  - CLI tools belong in mise, not the Brewfile, so they still install where Homebrew is skipped

### Shell Configuration

**dot_zshrc.tmpl** provides:
- Vi mode bindings (`bindkey -v`)
- Starship prompt integration
- Tool initialization: mise, fzf, kubectl, flux, zoxide, atuin
- Aliases: `lsd` for `ls`, `bat` for `cat`, `z` for `cd` (via zoxide)
- History: 50,000 entries with duplicate filtering

### Neovim Configuration

Located in `dot_config/nvim/`:
- LazyVim-based setup with custom plugins
- Key plugins: fzf-lua, telescope, multicursor, conform, lint
- Configured via Lua modules in `lua/config/` and `lua/plugins/`

## Common Commands

### Quick Reference (via Makefile)

```bash
# Initial setup (installs chezmoi and applies dotfiles)
make setup

# Apply dotfiles to home directory
make apply

# Show what would change (dry run)
make diff

# Re-add all modified managed files back to source
make re-add

# Install all tools (mise + Homebrew)
make install-tools

# Update all tools
make update-tools

# Pull latest changes and apply
make update
```

### Managing Dotfiles (Direct chezmoi commands)

```bash
# Apply changes from this repo to home directory
chezmoi apply --source=$(PWD)

# Edit a dotfile (automatically opens in $EDITOR)
chezmoi edit ~/.zshrc

# See what would change (dry run)
chezmoi diff --source=$(PWD)

# Add a new file to chezmoi management
chezmoi add ~/.config/newfile
```

### Tool Installation (Direct commands)

```bash
# Install all mise-managed tools
mise install

# Install Homebrew packages (macOS only)
brew bundle --file=~/.Brewfile

# Update tools
mise upgrade
brew upgrade
```

## Important Notes

- **Source directory**: This repository is the chezmoi source directory
- **Template variables**: Access via `.chezmoi.os`, `.data.remote`, etc.
- **Git integration**: chezmoi does not auto-commit or auto-push; changes are committed and pushed manually
- **Environment detection**: Remote environments (SSH, containers, Codespaces) are detected automatically
- **Conditional configs**: Use `{{ if eq .chezmoi.os "darwin" }}` for OS-specific settings
