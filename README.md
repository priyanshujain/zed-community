# zed-community

Zed with community patches that upstream has not merged yet. On every upstream stable release, CI applies the patches, builds Zed with its own bundle scripts, signs the macOS app and publishes both builds as a GitHub release. A failed patch opens an issue and the last good release stays current.

Patches:

- `patches/latex-math.patch` renders LaTeX math in the Markdown preview and the agent panel, from [zed#54668](https://github.com/zed-industries/zed/pull/54668).
- `patches/pdf-viewer.patch` opens PDF files in a tab, in local and remote projects, with text selection and live reload. It renders with [hayro](https://github.com/LaurenzV/hayro) and builds on [zed#51040](https://github.com/zed-industries/zed/pull/51040).

Each [release](https://github.com/priyanshujain/zed-community/releases) has a signed and notarized macOS DMG, Linux `.deb` and `.rpm` packages and tarballs. With Nix, use this repo as a flake input and apply `overlays.default`. The flake downloads the release build, so nothing compiles locally.
