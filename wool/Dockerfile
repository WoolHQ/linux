# Builds the kernel package. build.sh runs it, with the last commit as the context.

FROM ubuntu:26.04 AS base
SHELL ["/bin/bash", "-euo", "pipefail", "-c"]
ENV LC_ALL=C DEBIAN_FRONTEND=noninteractive
COPY wool/version wool/snapshot.sh /wool/
RUN /wool/snapshot.sh

# Ubuntu's own build of the same kernel, to compare with
FROM base AS ubuntu
RUN apt-get install -y -qq --no-install-recommends zstd
WORKDIR /ubuntu
RUN . /wool/version; apt-get download -q "linux-modules-${UBUNTU%.*}-generic=$UBUNTU"
RUN dpkg-deb -x linux-modules-*.deb . && rm linux-modules-*.deb \
  && find . -name '*.ko.zst' -print0 | xargs -0 -P "$(nproc)" -n 64 zstd -dq --rm

# Everything before compiling
FROM base AS configured
RUN apt-get install -y -qq --no-install-recommends \
  bc \
  bison \
  build-essential \
  cpio \
  debhelper \
  dwarves \
  flex \
  gawk \
  kmod \
  libdw-dev \
  libelf-dev \
  libssl-dev \
  openssl \
  python3 \
  rsync \
  xz-utils \
  zstd
COPY . /work/linux
WORKDIR /work/linux
RUN --mount=from=ubuntu,source=/ubuntu,target=/ubuntu wool/configure.sh

FROM configured AS compiled
# The C files that differ from Ubuntu's
ARG CHANGED
RUN --network=none wool/compile.sh

FROM base AS packaged
RUN apt-get install -y -qq --no-install-recommends kmod
COPY COPYING wool/control wool/check.sh wool/package.sh /wool/
COPY --from=compiled /image /image
RUN --mount=from=ubuntu,source=/ubuntu,target=/ubuntu /wool/check.sh
RUN /wool/package.sh

FROM scratch
COPY --from=packaged /package /
