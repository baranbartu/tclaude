#!/usr/bin/env bash
# Link tclaude into a folder on your PATH. Because it's a link, `git pull` in this repo updates it.
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)/tclaude"
chmod +x "$src"

# Prefer a bin folder that is already on PATH.
target=""
for d in "$HOME/.local/bin" "$HOME/bin"; do
  case ":$PATH:" in *":$d:"*) target=$d; break ;; esac
done
if [ -z "$target" ]; then
  target="$HOME/.local/bin"
  echo "Note: $target is not on your PATH. Add this to your ~/.zshrc (or ~/.bashrc):"
  echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
fi
mkdir -p "$target"

if [ -e "$target/tclaude" ] && [ ! -L "$target/tclaude" ]; then
  mv "$target/tclaude" "$target/tclaude.bak"
  echo "Kept your existing $target/tclaude as tclaude.bak"
fi
ln -sf "$src" "$target/tclaude"
echo "Installed: $target/tclaude -> $src"

command -v tmux >/dev/null || echo "Warning: tmux isn't installed. On macOS: brew install tmux"
command -v claude >/dev/null || echo "Warning: Claude Code ('claude') isn't on your PATH."
