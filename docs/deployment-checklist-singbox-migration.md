# Deployment checklist: XBoard -> sing-box migration

## Panel side
- [ ] New nodes inserted into `v2_server`
- [ ] Old nodes set `show = 0` if no longer needed
- [ ] `group_ids` correct
- [ ] protocol settings match exported subscription format

## Node side
- [ ] Domain resolves to target node host
- [ ] Ports listening
- [ ] TLS handshake works
- [ ] sing-box config passes validation
- [ ] systemd service enabled
- [ ] sync timer enabled

## Subscription validation
- [ ] old domain/ports absent from subscription
- [ ] new domain/ports present
- [ ] client import successful
- [ ] one live connection test successful

## Lifecycle validation
- [ ] add user -> appears after sync
- [ ] expire user -> removed after sync
- [ ] ban user -> removed after sync
- [ ] traffic exhausted user -> removed after sync
