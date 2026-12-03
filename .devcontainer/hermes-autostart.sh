#!/bin/bash
# Codespace 启动时自动恢复 Hermes 并启动 QQ 网关。
# postCreateCommand（新建/重建时）和 postStartCommand（每次启动时）都会跑它。
set -u
echo "$(date -u +%FT%TZ) autostart start" >> /workspaces/.hermes-autostart.log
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
if pgrep -f "gateway run" >/dev/null 2>&1; then
echo "$(date -u +%FT%TZ) gateway already running, skip" >> /workspaces/.hermes-autostart.log
  exit 0
fi
if [ -x "$HOME/.local/bin/hermes" ]; then
echo "$(date -u +%FT%TZ) starting gateway" >> /workspaces/.hermes-autostart.log
  nohup "$HOME/.local/bin/hermes" gateway run >/tmp/hermes-gateway.log 2>&1 &
fi
# One retry: wait 60s, check if the gateway is up; if not, start it once more.
sleep 60
if pgrep -f "gateway run" >/dev/null 2>&1; then
  echo "$(date -u +%FT%TZ) gateway running" >> /workspaces/.hermes-autostart.log
  exit 0
fi
echo "$(date -u +%FT%TZ) gateway not running after 60s, retrying once" >> /workspaces/.hermes-autostart.log
if [ -x "$HOME/.local/bin/hermes" ]; then
  nohup "$HOME/.local/bin/hermes" gateway run >>/tmp/hermes-gateway.log 2>&1 &
fi
