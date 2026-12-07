# zed-community

Zed with community patches that upstream has not merged yet. CI rebuilds it on every upstream stable release. A failed patch opens an issue and the last good release stays current.

Patches:

- `patches/latex-math.patch` renders LaTeX math in the Markdown preview and the agent panel, from [zed#54668](https://github.com/zed-industries/zed/pull/54668).
- `patches/pdf-viewer.patch` opens PDF files in a tab, in local and remote projects, with text selection and live reload. It renders with [hayro](https://github.com/LaurenzV/hayro) and builds on [zed#51040](https://github.com/zed-industries/zed/pull/51040).

Use it as a flake input and apply `overlays.default`, or run `nix run github:priyanshujain/zed-community`.
