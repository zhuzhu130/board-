# sing-box active-user sync from XBoard

This script synchronizes active XBoard users into a local sing-box config.

## What it does
- Fetches currently active users from XBoard
- Rewrites `users` for all `vless` and `vmess` inbounds in local sing-box config
- Validates config with `sing-box check`
- Restarts `sing-box-host.service` only when config changed

## Active user filter
A user is synced only if:
- `banned = 0`
- `expired_at >= now` or `expired_at IS NULL`
- `u + d < transfer_enable`

## Requirements
- local host has `sshpass`, `python3`, `sing-box`, `systemd`
- XBoard host can run `docker exec -i hkjsvpn999shop-web-1 php /www/tmp_export_active_users.php`

## Suggested systemd units
### service
```ini
[Unit]
Description=Sync sing-box users from XBoard
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/sync-singbox-from-xboard.sh
```

### timer
```ini
[Unit]
Description=Run sing-box/XBoard sync periodically

[Timer]
OnBootSec=30s
OnUnitActiveSec=60s
Persistent=true

[Install]
WantedBy=timers.target
```
