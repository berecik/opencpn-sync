# Context for Claude: opencpn-sync

State of the project on 2026-12-27. Keep this file current when a stage
closes or a rule changes; the stage-by-stage record is
`docs/PLAN-rust-zenoh.md` (in Polish).

## What this is

MarysiaNav, the navigation system of Marysia R&D: several running OpenCPN
instances, and devices around them on a boat, kept in
step: chart view, display switches, waypoints and routes, NMEA data. Five
public repositories under github.com/berecik; this one ties them together.

| Path here | Repository | Language | What |
|---|---|---|---|
| `plugin/` | sync_pi | C++ (wxWidgets), submodules `core/`, `client/` | the OpenCPN plugin "Sync": only the OpenCPN side |
| `core/` | opencpn-sync-core | Rust, Python tools | `sync-proto` (no_std wire format, NMEA 2000 wire logic, orders), `sync-node` (UDP multicast + Zenoh, dedup, virtual NMEA bus, tunnels, client gateway), `sync-ffi` (C interface `sync_core.h`), `sync-daemon` (`opencpn-syncd`), `zgate`, `tools/` |
| `client/` | opencpn-sync-client | HTML/JS, Flutter | `web/index.html` (served by a node's gateway), `app/` (Flutter: Android, iOS, macOS, web) |
| `firmware/` | opencpn-sync-firmware | Rust no_std | `sync-endpoint`: endpoint and control panel for microcontrollers; `docs/control-panel.md` |
| `OpenCPN/` | git subtree of OpenCPN/OpenCPN, tag `Release_5.14.2`, squashed | C++ (wxWidgets) | upstream's sources, to build the application the plugin is tried with; kept unchanged (`git subtree pull --prefix=OpenCPN --squash https://github.com/OpenCPN/OpenCPN <tag>` to move it) |
| `docs/`, `packaging/deb` | here | | roadmap; the daemon's .deb |

The submodules here follow `main` of each part
(`git submodule update --remote`). The plugin pins its own `core/` and
`client/` to released commits.

## Rules of the maintainer

- Talk to the maintainer in Polish. Code, comments, commits and documents in
  the repositories are in English, except `docs/PLAN-rust-zenoh.md`.
- **Never commit host names, real IP addresses or VPN addresses.** Documents
  say "the macOS host", "the Linux host". Machine-specific values live in
  untracked files (`plugin/deploy.conf`, see `deploy.conf.example`) and in
  private notes outside the repositories. Grep before every push.
- New work: a branch and a pull request in the repository of the part it
  touches. **Merge only when the maintainer asks.** After a merge: tag the
  core if its version changed, move the plugin's submodule pins, update the
  submodules here and the roadmap.
- Plugin API only. Changes to OpenCPN itself are collected as candidates
  (list below) for a dedicated branch that is not started without asking.
- A stock OpenCPN installation and its configuration on a maintainer's
  machine are never modified. Back a configuration up before changing it.
- Never replace the plugin inside a running OpenCPN. On macOS re-sign the
  application bundle after every change of the plugin.
- Say what was tested and what was not, in pull requests and in reports. A
  test that guards a fix is checked by putting the old behaviour back.
- Do not commit with failing tests; do not chain a commit after tests with
  `;`.

## Building and testing

    # core
    cd core && cargo test && sh sync-ffi/tests/run.sh
    tools/bus-lab.sh        # two daemons on a virtual CAN bus (Linux, user namespace)
    tools/signalk-lab.sh    # the Signal K client against real servers (Docker)
    target/debug/syncnode NAME [--ns NS] [--port P] [--secs N] [--command CODE VALUE NODE]...
                            # a node without OpenCPN: watch, or send orders

    # plugin (needs Rust, CMake, wxWidgets 3.2)
    cd plugin && git submodule update --init
    cmake -S . -B build && cmake --build build
    ci/package.sh TARGET VERSION ARCH   # tarball + catalog entry in dist/
    ci/flatpak-build.sh ; ci/debian.Dockerfile ; ci/android-build.sh
    scripts/deploy-remote.sh            # build and install on another host (deploy.conf)

    # client
    cd client && node test/page.test.js
    cd client/app && flutter test && flutter build apk --release

    # firmware
    cd firmware && cargo test && cargo build -p sync-endpoint --release --target thumbv6m-none-eabi

    # daemon package
    packaging/deb/build.sh

Testing the plugin by hand: a copy of the OpenCPN application with a
throwaway `--configdir` per instance, its own `Namespace` and `UdpPort` in
`[PlugIns/Sync]` so it stays apart from the instances in use. Start GUI test
instances in the background (`open -g -n` on macOS).

## Where things stand

Versions: plugin 0.7.0 on `main` (released: 0.6.0, in a pull request to
OpenCPN's Alpha catalog, OpenCPN/plugins #1514, unanswered); core v0.11.0, which
the plugin pins.

Done and merged:
- stages 1-6: Rust core behind a C interface, UDP + Zenoh at once with
  duplicate removal, virtual NMEA bus, tunnels through NMEA 2000 (PGN 130816)
  and NMEA 0183 (`$PSYNC`), client gateway (WebSocket, tokens, MBTiles,
  DNS-SD);
- stage 7 (closed in software): daemon with SocketCAN, serial/TCP/UDP 0183,
  Signal K client, .deb with a systemd unit;
- stage 8 (open): Flutter client; the chart as OpenCPN draws it sent to
  clients (`sc_gateway_chart`, `/chart.jpg`); **two views in the plugin**,
  the shared one and the instance's own, switched by the toolbar toggle, a
  hardware switch or a key, neither changing the other (`SharedView`,
  `LocalView`) - a hard requirement of the maintainer; orders from input
  devices (`FOLLOW`, `KEY`), key actions (`Keys`) and captions
  (`KeyLabels`); control panel code and design in the firmware; the plugin
  built for OpenCPN on Android (arm64);
- stage 9 (begun): chart files from host to host in the core and the
  daemon (`gateway::shares`, `gateway::fetch`, `sc_gateway_share`,
  `[[gateway.share]]` and `[[charts]]` in the daemon's configuration, core
  0.10.0), and in the plugin: it shares OpenCPN's chart directories
  (`ShareCharts`) and keeps a copy of another host's group (`FetchCharts`,
  through `sc_chart_copy_*` of core 0.11.0), added to OpenCPN's chart
  database. Only hosts and daemons hold chart files; a client shows a
  host's screen and needs none.

Run on real things: macOS and Linux hosts (source-built OpenCPN, Flatpak,
Debian 12); one Android tablet (OpenCPN 5.14.2 from Google Play with the
plugin imported, and the Flutter client). Not yet: real NMEA 2000 or serial
hardware, any microcontroller, Windows, iOS, arm64 Linux.

Known gaps, in the order they hurt:
- on the tablet the key captions are dark text on a dark bar and cover the
  scale bar and the zoom buttons; the toolbar toggle by touch, the default
  node name from the device model and the Networks and NMEA tabs of the
  preferences dialog were not tried there (seen there: view sync both ways,
  the chart picture, the two views by a remote order, key orders, the Sync
  and Clients tabs);
- the Flutter client beside OpenCPN on the same tablet gets a stale chart
  picture (OpenCPN does not draw in the background); in portrait it shows
  bands and its status line sits under the Android task bar;
- copying the chart window as a fallback (a host that never calls the
  overlay) has not run since it was limited to that case;
- the chart picture without OpenGL has never run (OpenCPN crashes on its own
  with `--no_opengl` on the macOS host; the Linux test display never
  painted);
- chart sharing in the plugin (`ShareCharts`, `FetchCharts`; sync_pi #10,
  #11, core 0.11.0) ran on macOS with test files only: no real chart set,
  no drawing from a copy, no viewing token, no interrupted copy, not the
  preferences fields, not Linux or Android. One host and one group; a
  directory the other host stops sharing stays in OpenCPN's list;
- the two views were tested through scale only;
- `key:` actions and navigation mode actions are untested; colour scheme
  and zoom actions ran on the tablet only;
- Windows: no build. A Windows machine for it exists with the maintainer.

Next, from the roadmap: finish stage 8 (DNS-SD discovery in the client,
route editing, client on iOS, the core inside the app through FFI), stage 9
(chart files and chart groups between nodes), stage 10 (firmware on a
board), hardware trials of stage 7.

## Things learned the hard way

- OpenCPN on Android: files are in
  `/sdcard/Android/data/org.opencpn.opencpn/files` (`opencpn.conf`,
  `opencpn.log`, `Charts/`), reachable with adb. It saves its configuration
  on exit: leave it with the back key twice before editing. "Import
  plugin..." appears only with `CatalogExpert=1` in `[PlugIns]`. Editing
  `[ChartDirectories]` by hand did not always rebuild the chart database;
  delete `chartlist.dat` to force it.
- **A large chart database makes OpenCPN on the tablet slow.** Same place,
  same six swipes: 107 charts in the database 1.6 s of CPU, 7 364 charts
  4.4 s, 28 730 charts 11.8 s; untouched it burns 0.7 / 2.5 / 5.3 s per 20 s.
  Disabling the plugin made no difference; turning chart outlines off
  roughly halved it. Whether a chart group helps was not measured. Keep only the needed chart folders in the list on a tablet.
- Android plugin build: headers and a link library come from
  bdbcat/OCPNAndroidCommon (wxWidgets 3.1 over Qt, plugin API 1.18); what
  the plugin uses beyond 1.18 is left undefined at link time and found in the
  running OpenCPN. OpenGL ES: read pixels as RGBA. A device calls itself
  "localhost".
- OpenCPN for Android cannot be built from the public sources as an
  application: the Java side in the tree is from 2015 and lacks most of what
  the native code calls.
- Zenoh: TCP links only, every node is a router, one link per node pair
  (7-20 s gap when a link is lost), which is why UDP multicast runs beside
  it.
- Stripping a macOS library drops its ad-hoc signature; sign again or it
  will not load on Apple silicon.
- GitHub's `macos-14` runner label cancels jobs; use `macos-latest`.
- RapidJSON 1.1.0 as fetched does not compile with recent clang.
- A deploy script that pipes the build through `tail` hides a failed build.

## Candidates for a branch of OpenCPN itself (not started)

- chart groups have no plugin API (writing them to the configuration needs a
  restart);
- per-frame cost that grows with the size of the chart database (seen on
  Android);
- passing touch and key events to a canvas from a plugin;
- `--no_opengl` crash at start on macOS (colour conversion in CoreGraphics).
