#!/bin/bash
# Remove net-combine. Run as root: sudo ./uninstall.sh
# Keeps /etc/net-combine.conf and the "Phone tether" NetworkManager profile.
[ "$(id -u)" = 0 ] || { echo "Run as root: sudo ./uninstall.sh" >&2; exit 1; }
# Leave game mode, so the phone connects on plug again.
nmcli connection modify "Phone tether" connection.autoconnect yes 2>/dev/null
systemctl disable --now net-combine.service 2>/dev/null
rm -f /usr/local/bin/net-combine /usr/local/bin/net-combine-game \
  /usr/local/share/applications/net-combine-game.desktop /etc/systemd/system/net-combine.service
systemctl daemon-reload
echo "Removed. To delete the phone profile too: nmcli connection delete 'Phone tether'"
