# Local test image for ffi-libfuse, independent of the host's libfuse and AppArmor configuration
#
# Build args:
#   RUBY_VERSION     official ruby image tag prefix (eg 3.3, 3.4, 4.0, 4.1)
#   DEBIAN           debian release for the ruby image (eg trixie)
#   LIBFUSE_VERSION  build libfuse3 from source at this tag (eg 3.16.2, 3.18.2), empty to use the distro fuse3 package
#
# See docker/test.sh for running
ARG RUBY_VERSION=3.4
ARG DEBIAN=trixie
FROM ruby:${RUBY_VERSION}-${DEBIAN}

ARG LIBFUSE_VERSION=

# libfuse2t64 for Fuse2 (fusermount from fuse3)
# fuse3 for libfuse3 and fusermount3, unless building from source, which installs both
# (the distro libfuse3.so.4 would otherwise be preferred over an older source built libfuse3.so.3)
RUN apt-get update -qq \
 && apt-get install -y -qq --no-install-recommends libfuse2t64 libffi-dev pkg-config \
 && if [ -z "${LIBFUSE_VERSION}" ]; then \
      apt-get install -y -qq --no-install-recommends fuse3; \
    else \
      apt-get install -y -qq --no-install-recommends meson ninja-build \
      && curl -sSL "https://github.com/libfuse/libfuse/archive/refs/tags/fuse-${LIBFUSE_VERSION}.tar.gz" | tar -xz -C /tmp \
      && cd "/tmp/libfuse-fuse-${LIBFUSE_VERSION}" \
      && MESON_OPTS="-Dexamples=false -Dtests=false -Dudevrulesdir=/tmp/udev" \
      && if grep -q "option('initscriptdir'" meson_options.txt; then MESON_OPTS="${MESON_OPTS} -Dinitscriptdir="; fi \
      && meson setup build --prefix=/usr/local ${MESON_OPTS} \
      && ninja -C build install \
      && ldconfig \
      && rm -rf "/tmp/libfuse-fuse-${LIBFUSE_VERSION}"; \
    fi \
 && rm -rf /var/lib/apt/lists/* \
 && for c in /etc/fuse.conf /usr/local/etc/fuse.conf; do mkdir -p "$(dirname $c)"; echo user_allow_other >> "$c"; done \
 && ls -l "$(command -v fusermount3)"

# Run tests as a non-root user so mounts go through the setuid fusermount, as they do in CI
RUN useradd --create-home --uid 1000 fuse \
 && mkdir -p /bundle && chown fuse /bundle
# Use a container-local Gemfile (and therefore Gemfile.lock) that evaluates the project Gemfile,
# so the host's Gemfile.lock is neither used nor rewritten
RUN mkdir /etc/ffi-libfuse && chown fuse /etc/ffi-libfuse
COPY --chown=fuse Gemfile /etc/ffi-libfuse/Gemfile
ENV BUNDLE_PATH=/bundle BUNDLE_APP_CONFIG=/bundle BUNDLE_GEMFILE=/etc/ffi-libfuse/Gemfile
USER fuse
WORKDIR /src
