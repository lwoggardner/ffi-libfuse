# TODO

Known issues and deferred work. Move items to GitHub issues when they are picked up.

## Platform support

- macOS: load macFUSE 5's libfuse3 (only `libfuse.2.dylib` on `x86_64-darwin` is searched today, nothing for
  `arm64-darwin`), support the FSKit backend (`-o backend=fskit`), and find a way to run macOS in CI
  (GitHub hosted runners cannot load the macFUSE kernel extension; FSKit untested; EC2 Mac as a self-hosted option).
- Decide whether to deprecate libfuse2 (Fuse2) on Linux: README Requirements note, optional one-time load warning.
  macOS still needs Fuse2 until macFUSE libfuse3 support is added. Adapter::Fuse3Support would keep Fuse2 API
  filesystems working on libfuse3.
- libfuse 3.17/3.18 new features (passthrough, statx, `fuse_file_info` additions such as `kill_suidgid`)
  - compatibility only has been done so far.

## Ideas

- Ractor support: ffi supports Ractors since 1.16 (frozen FFI::Library modules, no new structs in non-main Ractors).
  FUSE callbacks delegate to the user's operations object, which would need to be Ractor shareable.
  Potentially a way around the GVL for multi-threaded filesystems.
- Native multi-threaded loop cannot daemonize (`run_native` raises, spec skipped "why does this hang?").
  `fuse_daemonize` forks in C, bypassing Ruby's fork handling, so the child inherits Ruby thread/GVL state
  without Ruby resetting it. Also affects ffi's callback dispatcher thread, whose restart-after-fork (ffi 1.17.1)
  only hooks Ruby's fork.

## CI

- `GoogleCloudPlatform/release-please-action@v3` is archived; migrate to `googleapis/release-please-action@v4`
  (needs release-please-config.json / manifest in place of the action inputs).
- build-alpine is pinned to ubuntu-24.04 until jirutka/setup-alpine#39 (sudo on Ubuntu 26.04) is fixed.
- spec/ffi/libfuse/thread_pool_test.rb 'keeps idle threads at max_idle_threads' is timing dependent
  (`thread_count >= 5`); failed once on GitHub (Ruby 3.3, ubuntu-latest, fuse3, run 53098238544), passed on rerun.
