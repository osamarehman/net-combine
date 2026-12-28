#!/bin/bash
# Install net-combine. Run as root: sudo ./install.sh
set -e
[ "$(id -u)" = 0 ] || { echo "Run as root: sudo ./install.sh" >&2; exit 1; }
cd "$(dirname "$0")"
for c in ip curl nmcli systemctl; do
  command -v "$c" >/dev/null || { echo "Missing command: $c" >&2; exit 1; }
done

PROFILE="Phone tether"
install -D -m 755 net-combine /usr/local/bin/net-combine
install -D -m 755 net-combine-game /usr/local/bin/net-combine-game
install -D -m 644 net-combine-game.desktop /usr/local/share/applications/net-combine-game.desktop
install -D -m 644 net-combine.service /etc/systemd/system/net-combine.service
[ -e /etc/net-combine.conf ] || install -m 644 net-combine.conf.example /etc/net-combine.conf
command -v restorecon >/dev/null && restorecon /usr/local/bin/net-combine /usr/local/bin/net-combine-game /etc/systemd/system/net-combine.service /etc/net-combine.conf

# One saved profile for any phone tether: connects on plug, marked metered, ranked
# below the main link, IPv4 only so no traffic leaks to the phone over IPv6.
if ! nmcli -g NAME connection show | grep -qxF "$PROFILE"; then
  nmcli connection add type ethernet con-name "$PROFILE" ifname '*' \
    match.driver "rndis_host,ipheth" connection.autoconnect yes connection.metered yes \
    ipv4.route-metric 600 ipv6.method disabled >/dev/null
  echo "Created NetworkManager profile '$PROFILE'."
fi

systemctl daemon-reload
systemctl enable net-combine.service >/dev/null 2>&1
systemctl restart net-combine.service
echo "net-combine is running. Log: journalctl -u net-combine -f"
