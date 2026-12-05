# opencpn-sync

The repository of **MarysiaNav**, the navigation system of Marysia R&D.

MarysiaNav keeps OpenCPN instances, and what is around them on a boat, in
step: chart view, routes and waypoints, and the NMEA data each one
receives, over IP networks and over the instrument buses themselves. Its
parts are an OpenCPN plugin ("Sync"), a daemon for machines without
OpenCPN, clients for phones, tablets and browsers, and firmware for small
devices on the buses.

This repository ties the parts together; each is a repository of its own.

| Path | Repository | What |
|---|---|---|
| `plugin/` | [sync_pi](https://github.com/berecik/sync_pi) | the OpenCPN plugin "Sync" |
| `core/` | [opencpn-sync-core](https://github.com/berecik/opencpn-sync-core) | shared libraries and tools: protocol (`no_std`), node with UDP + Zenoh, virtual NMEA bus, tunnels, client gateway, C interface; Python stand-ins for instruments |
| `client/` | [opencpn-sync-client](https://github.com/berecik/opencpn-sync-client) | client applications: the web page served by a node's gateway, a Flutter app |
| `firmware/` | [opencpn-sync-firmware](https://github.com/berecik/opencpn-sync-firmware) | endpoint protocol and control panel for small devices on NMEA 2000 / NMEA 0183 |
| `OpenCPN/` | a copy of [OpenCPN](https://github.com/OpenCPN/OpenCPN) 5.14.2 (git subtree) | the application the plugin is built for and tried with, unchanged |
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
on x86-64 and submitted to the Alpha plugin catalog of OpenCPN. On `main`
(plugin 0.7, core 0.10): the chart as OpenCPN draws it in the clients, a
shared and an own view per instance, hardware controls, a Flutter client,
a build for OpenCPN on Android that runs on one tablet, and chart files
copied from host to host through the gateway (in the core and the daemon;
the plugin does not offer it yet). Everything is
experimental: it has run between macOS and Linux hosts, on one Android
tablet and on simulated buses, not yet on real NMEA 2000 or serial hardware,
and no firmware has run on a microcontroller. See `docs/PLAN-rust-zenoh.md`;
`CLAUDE.md` is a summary of the state and the working rules.

## Licence

GPL-2.0-or-later.
