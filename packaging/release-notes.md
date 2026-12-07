Zed @VERSION@ with the community patches in this repo. Upstream notes: https://github.com/zed-industries/zed/releases/tag/v@VERSION@

- macOS (Apple Silicon): `Zed-aarch64.dmg`, signed and notarized. Open it and drag Zed to Applications.
- Debian or Ubuntu: `sudo apt install ./zed-community_*.deb`
- Fedora or RHEL: `sudo dnf install ./zed-community-*.rpm`
- Any Linux: extract `zed-x86_64-linux.tar.gz` and run `zed.app/bin/zed`.
- Nix: use this repo as a flake input and apply `overlays.default`.

Zed's built-in updater is off in this build. New versions arrive here as new releases.
