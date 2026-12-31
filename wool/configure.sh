#!/bin/bash
# Gives the source Ubuntu's configuration, and fails if anything else than expected differs from it.
set -euo pipefail
# shellcheck source=version
. wool/version

# bindeb-pkg makes a debian/ of its own, so what the build needs from Ubuntu's moves out first.
debian/rules debian/canonical-certs.pem debian/canonical-revoked-certs.pem
cp debian/canonical-certs.pem debian/canonical-revoked-certs.pem certs/
install -D -m 755 debian/scripts/sign-module wool-sign/debian/scripts/sign-module
cp debian/debian.env debian/signature-inclusion wool-sign/debian/
mv debian ../debian.ubuntu

base=$(make -s kernelversion)
cp /ubuntu/boot/config-*-generic .config
# The Rust tools are not installed, so olddefconfig turns Rust off.
./scripts/config --set-str SYSTEM_TRUSTED_KEYS certs/canonical-certs.pem \
  --set-str SYSTEM_REVOCATION_KEYS certs/canonical-revoked-certs.pem \
  --set-str LOCALVERSION "${RELEASE#"$base"}" --disable LOCALVERSION_AUTO
make olddefconfig
make -s syncconfig
release=$(make -s kernelrelease)
[[ $release == "$RELEASE" ]] || { echo "ERROR: the kernel calls itself $release, not $RELEASE"; exit 1; }

differences=$(diff <(grep -v '^#' /ubuntu/boot/config-*-generic) <(grep -v '^#' .config) | grep '^[<>]' \
  | grep -vE '^. CONFIG_(RUST[A-Z_]*|BINDGEN_VERSION_TEXT|AMCC_QT2025_PHY|CC_VERSION_TEXT|LOCALVERSION|SYSTEM_TRUSTED_KEYS|SYSTEM_REVOCATION_KEYS)=' || true)
[[ -z $differences ]] || { echo "ERROR: unexpected differences from Ubuntu's configuration:"; echo "$differences"; exit 1; }
