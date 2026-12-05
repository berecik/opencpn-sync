# opencpn-sync

Keeps OpenCPN instances, and what is around them on a boat, in step: chart
view, routes and waypoints, and the NMEA data each one receives, over IP
networks and over the instrument buses themselves.

This repository ties the parts together; each is a repository of its own.

| Path | Repository | What |
|---|---|---|
| `plugin/` | [sync_pi](https://github.com/berecik/sync_pi) | the OpenCPN plugin "Sync" |
| `core/` | [opencpn-sync-core](https://github.com/berecik/opencpn-sync-core) | shared libraries and tools: protocol (`no_std`), node with UDP + Zenoh, virtual NMEA bus, tunnels, client gateway, C interface; Python stand-ins for instruments |
| `client/` | [opencpn-sync-client](https://github.com/berecik/opencpn-sync-client) | client applications: the web page served by a node's gateway, a Flutter app |
| `firmware/` | [opencpn-sync-firmware](https://github.com/berecik/opencpn-sync-firmware) | endpoint protocol and control panel for small devices on NMEA 2000 / NMEA 0183 |
| `mobile/` | [MobileCPN](https://github.com/berecik/MobileCPN) | a navigation application for Android and iOS (Flutter on OpenCPN's chart code), also a client of a node's gateway |
| `docs/` | | roadmap and results of each stage (in Polish) |

    git clone https://github.com/berecik/opencpn-sync
    cd opencpn-sync && git submodule update --init

Without `--recursive`: `mobile/` has the OpenCPN sources as submodules of
its own, and the plugin its pinned core and client; fetch those where you
work on them (`git -C plugin submodule update --init`).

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
on x86-64 and submitted to the Alpha plugin catalog of OpenCPN. On `main`
(plugin 0.7, core 0.9): the chart as OpenCPN draws it in the clients, a
shared and an own view per instance, hardware controls, a Flutter client,
and a build for OpenCPN on Android that runs on one tablet. Everything is
experimental: it has run between macOS and Linux hosts, on one Android
tablet and on simulated buses, not yet on real NMEA 2000 or serial hardware,
and no firmware has run on a microcontroller. See `docs/PLAN-rust-zenoh.md`;
`CLAUDE.md` is a summary of the state and the working rules.

## Licence

GPL-2.0-or-later.
