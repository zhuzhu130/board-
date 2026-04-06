#!/usr/bin/env bash
set -euo pipefail

XBOARD_HOST="${XBOARD_HOST:-103.23.148.126}"
XBOARD_PORT="${XBOARD_PORT:-7331}"
XBOARD_USER="${XBOARD_USER:-root}"
XBOARD_PASS="${XBOARD_PASS:-CHANGE_ME}"
CONFIG_PATH="${CONFIG_PATH:-/etc/sing-box/config.json}"
TMP_JSON="${TMP_JSON:-/tmp/xboard_active_users.json}"
TMP_BUILD="${TMP_BUILD:-/tmp/singbox_config.new.json}"

sshpass -p "$XBOARD_PASS" ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -p "$XBOARD_PORT" "$XBOARD_USER@$XBOARD_HOST" "docker exec -i hkjsvpn999shop-web-1 php /www/tmp_export_active_users.php" > "$TMP_JSON"

cat > /tmp/sb_sync_merge.py <<PY
import json
from pathlib import Path
config_path = Path(/etc/sing-box/config.json)
users_path = Path(/tmp/xboard_active_users.json)
out_path = Path(/tmp/singbox_config.new.json)

cfg = json.loads(config_path.read_text(encoding=utf-8))
active = json.loads(users_path.read_text(encoding=utf-8))
users = [{"name": f"user-{u[id]}:{u[email]}", "uuid": u[uuid]} for u in active]
for ib in cfg.get(inbounds, []):
    if ib.get(type) in (vless, vmess):
        ib[users] = users
out_path.write_text(json.dumps(cfg, ensure_ascii=False, indent=2), encoding=utf-8)
print(f"users={len(users)} inbounds={len(cfg.get(inbounds, []))}")
PY
python3 /tmp/sb_sync_merge.py

sing-box check -c "$TMP_BUILD"
if cmp -s "$TMP_BUILD" "$CONFIG_PATH"; then
  echo no changes
  exit 0
fi
cp -f "$TMP_BUILD" "$CONFIG_PATH"
systemctl restart sing-box-host.service
sleep 1
systemctl is-active sing-box-host.service
