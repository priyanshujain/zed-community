{
  description = "Zed with community patches, prebuilt on each upstream release";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      release = builtins.fromJSON (builtins.readFile ./release.json);
      systems = builtins.attrNames release.assets;
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
      zedFor = pkgs:
        let
          asset = release.assets.${pkgs.stdenv.hostPlatform.system};
          meta = {
            description = "Zed with community patches";
            homepage = "https://github.com/priyanshujain/zed-community";
            mainProgram = "zeditor";
            platforms = systems;
          };
        in
        pkgs.stdenvNoCC.mkDerivation {
          pname = "zed-editor";
          inherit (release) version;
          inherit meta;
          src = pkgs.fetchurl { inherit (asset) url hash; };
          sourceRoot = ".";
          dontConfigure = true;
          dontBuild = true;
          dontFixup = true;
          installPhase =
            if pkgs.stdenv.hostPlatform.isDarwin then ''
              mkdir -p $out/Applications $out/bin
              cp -R Zed.app $out/Applications/
              ln -s $out/Applications/Zed.app/Contents/MacOS/cli $out/bin/zeditor
            '' else ''
              mkdir -p $out/libexec $out/bin $out/share/applications $out/share/icons
              cp -R zed.app $out/libexec/
              ln -s $out/libexec/zed.app/bin/zed $out/bin/zeditor
              cp -R zed.app/share/icons/. $out/share/icons/
              sed -e "s|^TryExec=.*|TryExec=$out/bin/zeditor|" \
                  -e "s|^Exec=[^ ]*|Exec=$out/bin/zeditor|" \
                  -e "s|^Icon=.*|Icon=zed|" \
                  zed.app/share/applications/dev.zed.Zed.desktop > $out/share/applications/dev.zed.Zed.desktop
            '';
        };
    in
    {
      packages = forAll (pkgs: rec {
        zed-editor = zedFor pkgs;
        default = zed-editor;
      });
      overlays.default = final: _: { zed-editor = zedFor final; };
    };
}
