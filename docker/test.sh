#!/usr/bin/env bash
# Run the test suite in docker against a chosen ruby and libfuse
#
# Usage: docker/test.sh [-r RUBY_VERSION] [-l LIBFUSE_VERSION] [-2] [-- command...]
#   -r  ruby version (default 3.4)
#   -l  build libfuse3 from source at this version (default: distro fuse3)
#   -2  test against Fuse2 (libfuse.so.2)
#   command defaults to: bundle exec rake test
#
# The source directory is mounted read-write at /src (Gemfile.lock is rewritten for the container's ruby).
# Gems are cached in a docker volume per image.
set -euo pipefail

RUBY_VERSION=3.4
LIBFUSE_VERSION=
LIBFUSE=
while getopts "r:l:2" opt; do
  case $opt in
    r) RUBY_VERSION=$OPTARG ;;
    l) LIBFUSE_VERSION=$OPTARG ;;
    2) LIBFUSE=libfuse.so.2 ;;
    *) exit 2 ;;
  esac
done
shift $((OPTIND - 1))
[ "${1:-}" = "--" ] && shift
(( $# )) || set -- bash -c 'bundle install --quiet && bundle exec rake test'

ROOT=$(cd "$(dirname "$0")/.." && pwd)
TAG="ffi-libfuse-test:ruby${RUBY_VERSION}-fuse${LIBFUSE_VERSION:-distro}"

docker build -q -t "$TAG" \
  --build-arg RUBY_VERSION="$RUBY_VERSION" --build-arg LIBFUSE_VERSION="$LIBFUSE_VERSION" \
  "$ROOT/docker" >/dev/null

# FUSE needs the device, SYS_ADMIN for fusermount3 mount(2) and DAC_READ_SEARCH for it to
# resolve a 0700 mountpoint (eg from Dir.mktmpdir) as root.
# apparmor=unconfined because docker's default profile denies mount.
exec docker run --rm -i \
  --device /dev/fuse --cap-add SYS_ADMIN --cap-add DAC_READ_SEARCH --security-opt apparmor=unconfined \
  --user "$(id -u):$(id -g)" \
  -v "$ROOT:/src" -v "${TAG//[:.]/_}-bundle:/bundle" \
  ${LIBFUSE:+-e LIBFUSE=$LIBFUSE} \
  "$TAG" "$@"
