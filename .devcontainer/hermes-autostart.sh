#!/bin/bash
# Codespace 启动时自动恢复 Hermes 并启动 QQ 网关。
# postCreateCommand（新建/重建时）和 postStartCommand（每次启动时）都会跑它。
set -u
BACKUP_DIR="/workspaces/.hermes-data"
LAUNCHER_BACKUP="/workspaces/.hermes-launcher"
if [ ! -e "$HOME/.hermes" ] && [ -d "$BACKUP_DIR" ]; then
  ln -sfn "$BACKUP_DIR" "$HOME/.hermes"
fi
if [ ! -x "$HOME/.local/bin/hermes" ] && [ -f "$LAUNCHER_BACKUP" ]; then
  mkdir -p "$HOME/.local/bin"
  cp "$LAUNCHER_BACKUP" "$HOME/.local/bin/hermes"
  chmod +x "$HOME/.local/bin/hermes"
fi
if pgrep -f "hermes_cli/main.py gateway run" >/dev/null 2>&1; then
  exit 0
fi
if [ -x "$HOME/.local/bin/hermes" ]; then
  nohup "$HOME/.local/bin/hermes" gateway run >/tmp/hermes-gateway.log 2>&1 &
fi
