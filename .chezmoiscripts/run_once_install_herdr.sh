#!/bin/bash
set -euo pipefail

# herdr is not in the mise registry. Its installer drops one checksum-verified binary into
# ~/.local/bin, so it needs neither Homebrew nor admin rights. Check the file as well as PATH:
# on a fresh machine ~/.local/bin is not on PATH yet when chezmoi runs this.
if ! command -v herdr >/dev/null && [[ ! -x "$HOME/.local/bin/herdr" ]]; then
  curl -fsSL https://herdr.dev/install.sh | sh
fi
