#!/bin/bash
# Puts the kernel package into the package wool-kernel, which only carries it. Wool Setup installs and signs it.
set -euo pipefail
# shellcheck source=version
. /wool/version

install -D -m 644 -t /files/usr/lib/wool-kernel "/image/$IMAGE"
install -D -m 644 /wool/COPYING /files/usr/share/doc/wool-kernel/copyright
mkdir /files/DEBIAN /package
sed "s/@VERSION@/$VERSION/" /wool/control >/files/DEBIAN/control
dpkg-deb --root-owner-group -Znone --build /files "/package/$PACKAGE"
