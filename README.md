# opencpn-sync

Keeps OpenCPN instances, and what is around them on a boat, in step: chart
view, routes and waypoints, and the NMEA data each one receives, over IP
networks and over the instrument buses themselves.

This repository ties the parts together; each is a repository of its own.

| Path | Repository | What |
|---|---|---|
| `plugin/` | [sync_pi](https://github.com/berecik/sync_pi) | the OpenCPN plugin "Sync" |
| `core/` | [opencpn-sync-core](https://github.com/berecik/opencpn-sync-core) | shared libraries and tools: protocol (`no_std`), node with UDP + Zenoh, virtual NMEA bus, tunnels, client gateway, C interface; Python stand-ins for instruments |
| `client/` | [opencpn-sync-client](https://github.com/berecik/opencpn-sync-client) | client applications: the web page served by a node's gateway |
| `firmware/` | [opencpn-sync-firmware](https://github.com/berecik/opencpn-sync-firmware) | endpoint protocol for small devices on NMEA 2000 / NMEA 0183 |
| `docs/` | | roadmap and results of each stage (in Polish) |

    git clone --recurse-submodules https://github.com/berecik/opencpn-sync

The plugin pins the versions of the core and the client it is built with
(its own submodules); the copies here follow the latest state of each part.

## The daemon package

`packaging/deb/build.sh` builds `opencpn-sync_<version>_<arch>.deb`: the
daemon `opencpn-syncd` from `core/`, a systemd unit, an example configuration
and the web client from `client/`. The service is installed but not started;
edit `/etc/opencpn-sync/syncd.toml`, then `systemctl enable --now
opencpn-sync`.

## Status

Plugin 0.6.0 is released for macOS, the Flatpak OpenCPN and Debian / Ubuntu
on x86-64 and submitted to the Alpha plugin catalog of OpenCPN. Everything is
experimental: it has run between macOS and Linux hosts and on simulated
buses, not yet on real NMEA 2000 or serial hardware, and no firmware has run
on a microcontroller. See `docs/PLAN-rust-zenoh.md`.

## Licence

GPL-2.0-or-later.
