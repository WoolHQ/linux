#!/bin/bash
# Builds the last commit in Docker and puts wool-kernel_*_amd64.deb into the folder wool/dist/.
# The builder holds the images, the cache and the source, and is deleted at the end.
set -euo pipefail
cd "$(dirname "$0")/.."
# shellcheck source=version
. wool/version
builder=wool-kernel-build

changed=$(git diff --name-only "Ubuntu-$UBUNTU" HEAD -- '*.c')
trap 'docker buildx rm --force "$builder"' EXIT
# Without a limit on the log, so it has all errors of the compiler.
docker buildx create --name "$builder" \
  --driver-opt env.BUILDKIT_STEP_LOG_MAX_SIZE=-1 --driver-opt env.BUILDKIT_STEP_LOG_MAX_SPEED=-1
git archive HEAD | docker buildx build --builder "$builder" --progress plain --file wool/Dockerfile \
  --build-arg "CHANGED=$changed" --output wool/dist "$@" -
echo "wool/dist/$PACKAGE"
