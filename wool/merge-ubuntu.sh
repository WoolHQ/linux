#!/bin/bash
# merge-ubuntu.sh VERSION: merges that version of Ubuntu's kernel, such as 7.0.0-59.59, and commits.
# Ubuntu must have released it, not only tagged it, because the build compares the result with Ubuntu's.
set -euo pipefail
cd "$(dirname "$0")/.."
ubuntu=$1

git fetch --no-tags https://git.launchpad.net/~ubuntu-kernel/ubuntu/+source/linux/+git/resolute tag "Ubuntu-$ubuntu"
git merge -m "Merge Ubuntu-$ubuntu" "Ubuntu-$ubuntu"
upstream=$(awk '/^(VERSION|PATCHLEVEL|SUBLEVEL) =/ {print $3}' Makefile | paste -sd .)
abi=${ubuntu#*-}
sed -i -e "s/^UBUNTU=.*/UBUNTU=$ubuntu/" -e "s/^RELEASE=.*/RELEASE=$upstream-${abi%.*}.1-wool/" \
  -e "s/^SNAPSHOT=.*/SNAPSHOT=$(date -u +%Y%m%dT%H%M%SZ)/" wool/version
git commit -m "wool: build Ubuntu-$ubuntu" wool/version
