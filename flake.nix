{
  description = "Zed with community patches applied on each upstream release";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, rust-overlay }:
    let
      release = builtins.fromJSON (builtins.readFile ./release.json);
      systems = [ "aarch64-darwin" "x86_64-darwin" "aarch64-linux" "x86_64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
      rustPlatformFor = pkgs:
        let
          rust = (rust-overlay.lib.mkRustBin { } pkgs).stable.${release.rustVersion}.minimal;
        in
        pkgs.makeRustPlatform { cargo = rust; rustc = rust; };
      zedFor = pkgs:
        let
          src = pkgs.applyPatches {
            name = "zed-${release.version}-community-src";
            src = pkgs.fetchFromGitHub {
              owner = "zed-industries";
              repo = "zed";
              tag = "v${release.version}";
              hash = release.srcHash;
            };
            patches = map (p: ./patches + "/${p}") (builtins.attrNames (builtins.readDir ./patches));
            postPatch = "cp ${./Cargo.lock} Cargo.lock";
          };
        in
        (pkgs.zed-editor.override { rustPlatform = rustPlatformFor pkgs; }).overrideAttrs (_: {
          inherit (release) version;
          inherit src;
          cargoDeps = (rustPlatformFor pkgs).fetchCargoVendor {
            inherit src;
            hash = release.cargoHash;
          };
        });
    in
    {
      packages = forAll (pkgs: rec {
        zed-editor = zedFor pkgs;
        default = zed-editor;
      });
      overlays.default = final: _: { zed-editor = zedFor final; };
    };
}
