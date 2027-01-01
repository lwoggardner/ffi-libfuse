# TODO

Known issues and deferred work. Move items to GitHub issues when they are picked up.

## Bugs

- `FFI::Stat#file?`, `#directory?`, `#symlink?` (lib/ffi/stat.rb) test the file type with `mode.anybits?(S_IFxxx)`.
  File types are not single bits: `S_IFLNK` (0o120000) and `S_IFSOCK` (0o140000) share the `S_IFREG` (0o100000) bit,
  so a symlink or socket also reports `file?`. Should compare `(mode & S_IFMT) == S_IFxxx`.
  (The setuid/setgid/sticky predicates are genuine single bits and are fine.)
- `Main.fuse_main` does not handle `fuse_parse_cmdline` returning nil (option parse error), so `run_args.delete`
  raises NoMethodError instead of returning an exit code. Candidate fix (`return 1 unless run_args`) is in local
  stash "fix34-fusebuf WIP".

## Platform support

- macOS: load macFUSE 5's libfuse3 (only `libfuse.2.dylib` on `x86_64-darwin` is searched today, nothing for
  `arm64-darwin`), support the FSKit backend (`-o backend=fskit`), and find a way to run macOS in CI
  (GitHub hosted runners cannot load the macFUSE kernel extension; FSKit untested; EC2 Mac as a self-hosted option).
- libfuse 3.17/3.18 new features (passthrough, statx, `fuse_file_info` additions such as `kill_suidgid`)
  - compatibility only has been done so far.

## CI

- `GoogleCloudPlatform/release-please-action@v3` is archived; migrate to `googleapis/release-please-action@v4`
  (needs release-please-config.json / manifest in place of the action inputs).
