# TODO

Known issues and deferred work. Move items to GitHub issues when they are picked up.

## Platform support

- macOS: load macFUSE 5's libfuse3 (only `libfuse.2.dylib` on `x86_64-darwin` is searched today, nothing for
  `arm64-darwin`), support the FSKit backend (`-o backend=fskit`), and find a way to run macOS in CI
  (GitHub hosted runners cannot load the macFUSE kernel extension; FSKit untested; EC2 Mac as a self-hosted option).
- libfuse 3.17/3.18 new features (passthrough, statx, `fuse_file_info` additions such as `kill_suidgid`)
  - compatibility only has been done so far.

## CI

- `GoogleCloudPlatform/release-please-action@v3` is archived; migrate to `googleapis/release-please-action@v4`
  (needs release-please-config.json / manifest in place of the action inputs).
