#!/bin/bash
# Makes apt use the Ubuntu archive as it was at $SNAPSHOT. The image can be newer than that, so this also
# moves the installed packages to the versions of that time. Otherwise the development packages don't fit.
set -euo pipefail
# shellcheck source=version
. /wool/version

echo 'Acquire::Retries "3";' >/etc/apt/apt.conf.d/90wool
apt-get update -qq --error-on=any
apt-get install -y -qq --no-install-recommends ca-certificates
printf 'Package: *\nPin: origin "snapshot.ubuntu.com"\nPin-Priority: 1001\n' >/etc/apt/preferences.d/wool
echo "APT::Snapshot \"$SNAPSHOT\";" >>/etc/apt/apt.conf.d/90wool
apt-get update -qq --error-on=any
apt-get dist-upgrade -y -qq --allow-downgrades
