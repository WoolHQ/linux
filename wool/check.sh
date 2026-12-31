#!/bin/bash
# Compares the modules in /image with those of Ubuntu in /ubuntu. Shows everything that is wrong, then fails.
set -euo pipefail
# shellcheck source=version
. /wool/version

bad=0
may_miss='^(qt2025|spl|zfs|v4l2loopback)$'
ok() { echo "  ok: $1"; }
bad() { echo "  FAILED: $1"; bad=1; }
signed() { [[ $(tail -c 28 "$1" | tr -d '\0') == "~Module signature appended~" ]]; }
list() { find "$1" -name '*.ko' -printf '%f\n' | sed 's/\.ko$//; y/-/_/' | sort; }
unsigned() {
  find "$1" -name '*.ko' -print0 | while IFS= read -r -d '' f; do signed "$f" || echo "${f##*/}"; done \
    | sed 's/\.ko$//; y/-/_/' | sort
}
same() { if [[ -z $2 ]]; then ok "$1"; else bad "$1 (< Ubuntu, > this package):"; echo "$2"; fi; }

cd "$(mktemp -d)"
dpkg-deb -x "/image/$IMAGE" .
modules=lib/modules/$RELEASE/kernel

for f in "boot/vmlinuz-$RELEASE" "boot/config-$RELEASE" "$modules"; do
  if [[ -e $f ]]; then ok "has $f"; else bad "$f is missing"; fi
done

same "same modules as Ubuntu" "$(diff <(list /ubuntu | grep -vE "$may_miss") <(list . | grep -vE "$may_miss") | grep '^[<>]' || true)"
same "same unsigned modules as Ubuntu" "$(diff <(unsigned /ubuntu | grep -vE "$may_miss") <(unsigned . | grep -vE "$may_miss") | grep '^[<>]' || true)"
for m in nvme amdgpu vfio-pci-core ext4; do
  f=$(find . -name "$m.ko")
  if [[ -n $f ]]; then
    if signed "$f"; then ok "$m is signed"; else bad "$m is not signed"; fi
  elif grep -q "/$m\.ko$" lib/modules/*/modules.builtin; then ok "$m is built in"
  else bad "$m is missing"; fi
done
for m in amdgpu:wool_tmr_mb amdgpu:wool_tmr_locked_mb vfio-pci-core:wool_gpu_cleanup; do
  f=$(find . -name "${m%:*}.ko")
  if [[ -n $f && $(modinfo -F parm "$f") == *"${m#*:}:"* ]]; then ok "${m%:*} has ${m#*:}"; else bad "${m%:*} has no ${m#*:} parameter"; fi
done
echo "  not checked: the changes to iommu/amd and tls, which leave no name in the package to look for"
[[ $bad -eq 0 ]] || { echo "ERROR: the package failed the checks above"; exit 1; }
