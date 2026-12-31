#!/bin/bash
# Compiles the kernel and puts its package into /image.
set -euo pipefail
# shellcheck source=version
. wool/version
log=/work/build.log

# --output-sync keeps the lines of parallel jobs whole, so the search for warnings below can find them.
if ! DEB_BUILD_PROFILES=pkg.linux-upstream.nokerneldbg KBUILD_BUILD_USER=wool KBUILD_BUILD_HOST=wool \
  nice make -j"$(nproc)" --output-sync KDEB_PKGVERSION="$VERSION" bindeb-pkg 2>&1 | tee "$log"; then
  echo "--- errors in the build"
  grep -nE 'error:|ERROR|^E: |\*\*\*' "$log" | head -n 10
  exit 1
fi

# The files that Wool changes must be in this kernel, without compiler warnings.
[[ -n $CHANGED ]] || { echo "ERROR: no file differs from Ubuntu's"; exit 1; }
for file in $CHANGED; do
  grep -qE "^ +CC (\[M\])? +${file%.c}\.o$" "$log" || { echo "ERROR: $file was not compiled"; exit 1; }
done
! grep -F 'warning:' "$log" | grep -F "$CHANGED" || { echo "ERROR: compiler warnings in the files that Wool changes"; exit 1; }

mkdir /image
mv "../$IMAGE" /image/
