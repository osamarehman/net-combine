# net-combine

Combine two internet connections on Linux: a wired or Wi-Fi link plus a phone's USB tethering. Downloads use both at once. Games stay on the main link. If one link dies, the other carries on.

It is one bash script and a systemd service. No VPN, no server, no proxy to point apps at.

Site: https://osamarehman.github.io/net-combine/

## What it does

- Both links have internet: new TCP connections are split between them by weight (3 to the main link, 2 to the phone by default). Steam, browsers, torrents and download managers open many connections, so their total speed adds up.
- All UDP stays on the main link. Game traffic and calls are UDP, so they never touch the phone.
- One link is down or has no internet: the combined route is removed and everything uses the link that works. It checks every 30 seconds.
- Game mode: one command or one launcher click turns the phone link off until you turn it back on.

Measured on the machine it was written for, 10 parallel downloads for 10 seconds: 981 KB/s on the cable plus 2381 KB/s on the phone, 3363 KB/s in total. The cable was shared with another download at the time.

## What it does not do

One single connection still uses one link. A single file download from a single connection is not faster. Making one stream faster than your fastest link needs a server at the far end, for example [OpenMPTCProuter](https://github.com/Ysurac/openmptcprouter).

## Requirements

- Linux with NetworkManager and systemd
- `ip` (iproute2), `curl`, `bash`
- A phone with USB tethering. Tested with Android (`rndis_host` driver) on Bazzite (Fedora Atomic). iPhone (`ipheth`) is in the driver list but not tested.

## Install

```sh
git clone https://github.com/osamarehman/net-combine.git
cd net-combine
sudo ./install.sh
```

The installer:

- copies `net-combine` and `net-combine-game` to `/usr/local/bin`
- adds `net-combine.service` and starts it
- writes `/etc/net-combine.conf` if there is none
- creates a NetworkManager profile named `Phone tether` that matches any phone tether, connects on plug, is marked metered and has IPv6 off

Then plug the phone in and turn on USB tethering. Watch it work:

```sh
journalctl -u net-combine -f
ip route show default
```

## Game mode

```sh
net-combine-game on       # phone link off, everything on the main link
net-combine-game off      # phone link back
net-combine-game toggle
net-combine-game status
```

The installer also adds a launcher named "Game Mode (phone link on/off)" to the app menu. Game mode survives replugging the phone and rebooting.

UDP already stays on the main link without game mode. Game mode is for the TCP side connections a game keeps open, such as login and matchmaking.

## Settings

Edit `/etc/net-combine.conf`, then run `sudo systemctl restart net-combine`.

| Setting | Default | Meaning |
|---|---|---|
| `PRIMARY` | empty | Main link, for example `enp10s0`. Empty picks the non-phone link with the best default route. |
| `W_PRIMARY` | `3` | Share of new TCP connections on the main link. |
| `W_TETHER` | `2` | Share on the phone. Set both close to the speed ratio of the links. |
| `UDP_ON_PRIMARY` | `1` | `1` keeps all UDP on the main link. `0` spreads UDP too. |
| `TETHER_DRIVERS` | `rndis_host ipheth` | Kernel drivers that mark a phone tether. |
| `TETHER_PROFILE` | `Phone tether` | NetworkManager profile that game mode switches. |
| `PROBE_URL`, `PROBE_EXPECT` | Fedora hotspot check, `OK` | Page fetched through each link, and the exact text it must return. |

## How it works

1. The service finds the phone by its kernel driver and reads each link's gateway and address.
2. It fetches a small page through each link. Both must answer.
3. It adds one IPv4 default route with two weighted next hops (metric 10), and sets `net.ipv4.fib_multipath_hash_policy=1` so the link is picked per connection.
4. It adds policy rules so a connection that already has a source address always leaves by the link that owns the address. Rule priorities 100 to 103 and routing tables 101 and 102 are used.
5. When a link loses its gateway or fails the check, or when the service stops, all of that is removed.

IPv6 is off on the phone profile. If the main link has no IPv6 and the phone does, IPv6 sites would use the phone even when you want it as backup only.

## Limits

- Open connections on a link that drops are lost and must reconnect. New connections use the other link at once.
- The two links have different public IPs. A site that ties a login to your IP can log you out.
- A site blocked on one of the two networks fails on some connections and works on a retry.
- A link that is up but has no internet is noticed within about 30 seconds.
- Phone data is used whenever the phone is plugged in and game mode is off.
- IPv4 only.

## Uninstall

```sh
sudo ./uninstall.sh
```

## Who built this

I'm Usama Rehman, an independent systems and AI engineer. I build custom CRMs, AI phone agents and coded automations, deploy each one on its own server and stay on to run it. If you need a system built for your business, [start a project](https://www.usamarehman.dev/#contact).

## License

MIT
