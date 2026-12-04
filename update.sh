#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")" && pwd)
version=${1:-$(gh release view -R zed-industries/zed --json tagName -q .tagName | sed 's/^v//')}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

git clone -q --depth 1 --branch "v$version" https://github.com/zed-industries/zed.git "$work/zed"
for patch in "$root"/patches/*.patch; do
  git -C "$work/zed" apply "$patch" || { echo "patch failed: $(basename "$patch")" >&2; exit 1; }
done
(cd "$work/zed" && CARGO_NET_GIT_FETCH_WITH_CLI=true cargo update --workspace)
cp "$work/zed/Cargo.lock" "$root/Cargo.lock"
rust_version=$(sed -n 's/^channel = "\(.*\)"/\1/p' "$work/zed/rust-toolchain.toml")

src_hash=$(nix flake prefetch --json "github:zed-industries/zed/v$version" | jq -r .hash)
fake=sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=
jq -n --arg v "$version" --arg s "$src_hash" --arg c "$fake" --arg r "$rust_version" \
  '{version: $v, srcHash: $s, cargoHash: $c, rustVersion: $r}' > "$root/release.json"
git -C "$root" add release.json Cargo.lock

build_log=$(cd "$root" && nix build .#zed-editor.cargoDeps --no-link 2>&1 || true)
cargo_hash=$(sed -n 's/.*got: *//p' <<<"$build_log" | tail -1)
[ -n "$cargo_hash" ] || { echo "$build_log" >&2; echo "could not compute cargoHash" >&2; exit 1; }
jq --arg c "$cargo_hash" '.cargoHash = $c' "$root/release.json" > "$work/release.json"
mv "$work/release.json" "$root/release.json"
echo "updated to $version"
