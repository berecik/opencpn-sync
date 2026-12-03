#!/bin/sh
# packaging/deb/build.sh
#
# Builds dist/opencpn-sync_<version>_<arch>.deb: the daemon, its systemd
# unit, an example configuration and the web client. Run it where the
# package should run at the oldest (see Dockerfile):
#
#   docker build -t opencpn-sync-deb packaging/deb
#   docker run --rm -u "$(id -u):$(id -g)" -e HOME=/tmp -v "$PWD":/src -w /src opencpn-sync-deb packaging/deb/build.sh
set -eu
cd "$(dirname "$0")/../.."
for part in core/Cargo.toml client/web/index.html; do
  [ -f "$part" ] || { echo "$part is missing: git submodule update --init" >&2; exit 1; }
done
version=$(sed -n 's/^version = "\(.*\)"/\1/p' core/Cargo.toml | head -1)
arch=$(dpkg --print-architecture)
stage=build/deb/opencpn-sync_${version}_$arch

cargo build --release -p sync-daemon --manifest-path core/Cargo.toml --target-dir build/deb/target

rm -rf "$stage"
install -D -m 755 build/deb/target/release/opencpn-syncd "$stage/usr/bin/opencpn-syncd"
install -D -m 644 packaging/deb/opencpn-sync.service "$stage/lib/systemd/system/opencpn-sync.service"
# The configuration can hold the gateway's tokens: readable by root only.
# systemd hands it to the service as a credential (see the unit).
install -D -m 600 core/sync-daemon/syncd.example.toml "$stage/etc/opencpn-sync/syncd.toml"
install -D -m 644 client/web/index.html "$stage/usr/share/opencpn-sync/web/index.html"
install -D -m 644 core/docs/GATEWAY.md "$stage/usr/share/doc/opencpn-sync/GATEWAY.md"
install -D -m 644 packaging/deb/copyright "$stage/usr/share/doc/opencpn-sync/copyright"
mkdir -p "$stage/DEBIAN"
echo /etc/opencpn-sync/syncd.toml > "$stage/DEBIAN/conffiles"
cat > "$stage/DEBIAN/control" <<CONTROL
Package: opencpn-sync
Version: $version
Section: misc
Priority: optional
Architecture: $arch
Depends: libc6 (>= 2.34), libgcc-s1
Maintainer: beret <https://github.com/berecik/opencpn-sync>
Homepage: https://github.com/berecik/opencpn-sync
Description: node of an OpenCPN Sync network without OpenCPN
 Listens on the instrument buses of a boat computer (NMEA 2000 through
 SocketCAN, NMEA 0183 on serial ports, TCP and UDP), shares what it hears
 with OpenCPN instances running the Sync plugin and with other nodes, links
 to nodes reachable only through a bus, and serves browsers and phones.
 .
 The service is installed but not started: edit /etc/opencpn-sync/syncd.toml,
 then "systemctl enable --now opencpn-sync".
CONTROL
cat > "$stage/DEBIAN/postinst" <<'SCRIPT'
#!/bin/sh
set -e
if [ -d /run/systemd/system ]; then
  systemctl daemon-reload || true
  # An upgrade of a running service: bring the new version up.
  if [ "$1" = configure ] && [ -n "$2" ] && systemctl is-active --quiet opencpn-sync; then
    systemctl restart opencpn-sync || true
  fi
fi
SCRIPT
cat > "$stage/DEBIAN/prerm" <<'SCRIPT'
#!/bin/sh
set -e
if [ "$1" = remove ] && [ -d /run/systemd/system ]; then
  systemctl disable --now opencpn-sync 2>/dev/null || true
fi
SCRIPT
chmod 755 "$stage/DEBIAN/postinst" "$stage/DEBIAN/prerm"
mkdir -p dist
dpkg-deb --build --root-owner-group "$stage" "dist/opencpn-sync_${version}_$arch.deb"
dpkg-deb --info "dist/opencpn-sync_${version}_$arch.deb" | sed -n '1,4p'
