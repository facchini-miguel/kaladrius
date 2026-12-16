#!/bin/bash
# Installs the packages of dist/ (deploy/package/build.sh) in clean containers of each supported
# family, with the Docker of each distribution's own repositories, and checks the command and
# Docker Compose are there: catches a dependency a distribution cannot satisfy. Run by CI on
# every push (ci.yml); the full installation (systemd, the system running, backups, updates)
# is tested in a virtual machine, see deploy/package/README.md. The images are only throwaway
# test containers with no credentials, so they follow their tags.
set -euo pipefail
cd "$(dirname "$0")/../.."
VERSION=$(sed -n 's/^VERSION=//p' dist/linux-package)
DEB=kaladrius_${VERSION}-1_amd64.deb
RPM=kaladrius-${VERSION}-1.x86_64.rpm
ARCH=kaladrius-${VERSION}-1-x86_64.pkg.tar.zst
# The .deb and the .rpm also add the package repository (decision 142); Arch Linux does not.
CHECK='kaladrius version && docker compose version && test -x /opt/kaladrius/bin/update.sh &&
  { test -e /etc/apt/sources.list.d/kaladrius.sources || test -e /etc/yum.repos.d/kaladrius.repo ||
    test -e /etc/zypp/repos.d/kaladrius.repo || command -v pacman >/dev/null; }'

# The distributions' servers fail now and then, and a version is released only when this passes: the
# installation gets three tries, each in a new container, so a try never starts from what a failed one
# left. The check gets one: it is about the package, not about a server.
install_on() {  # install_on IMAGE COMMAND
  local n code
  echo "== $1"
  for n in 1 2 3; do
    code=0
    docker run --rm -v "$PWD/dist:/dist:ro" "$1" sh -c "{ $2; } || exit 75; $CHECK" || code=$?
    case $code in
      0) return 0 ;;
      75 | 125) echo "Try $n of 3 failed: $1" >&2 ;;  # the installation, or the image's download (125)
      *) return "$code" ;;
    esac
    [ "$n" = 3 ] || sleep 20
  done
  return 1
}

install_on debian:13 "apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq /dist/$DEB >/dev/null"
install_on ubuntu:24.04 "apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq /dist/$DEB >/dev/null"
install_on fedora:43 "dnf -y -q install /dist/$RPM >/dev/null"
install_on opensuse/tumbleweed "zypper -q -n --no-gpg-checks install --allow-unsigned-rpm /dist/$RPM >/dev/null"
install_on archlinux:latest "pacman -Sy --noconfirm >/dev/null && pacman -U --noconfirm /dist/$ARCH >/dev/null"
echo "Installation checked on every distribution."
