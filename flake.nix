{
  description = "Luoke Labs packages for Nix";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      system = "aarch64-darwin";
      pkgs = nixpkgs.legacyPackages.${system};
      sources = builtins.fromJSON (builtins.readFile ./sources.json);
    in
    {
      packages.${system} = {
        # The executable published with each release of github.com/luokelabs/luoke-engine. It is not built here:
        # the build needs Xcode's Metal toolchain. It links only frameworks and libraries that ship with macOS.
        luoke-engine = pkgs.stdenvNoCC.mkDerivation {
          pname = "luoke-engine";
          inherit (sources.luoke-engine) version;

          src = pkgs.fetchurl { inherit (sources.luoke-engine) url sha256; };

          dontConfigure = true;
          dontBuild = true;
          # Leave the file as released: changing it would break its code signature.
          dontStrip = true;
          dontFixup = true;

          installPhase = ''
            runHook preInstall
            mkdir -p $out/bin $out/share/doc/luoke-engine
            cp luoke-engine $out/bin/luoke-engine
            chmod 755 $out/bin/luoke-engine
            cp LICENSE NOTICE THIRD-PARTY-PACKAGES.txt THIRD-PARTY-LICENSES.txt $out/share/doc/luoke-engine/
            runHook postInstall
          '';

          meta = {
            description = "On-device inference engine on MLX with an OpenAI-compatible server";
            homepage = "https://github.com/luokelabs/luoke-engine";
            license = pkgs.lib.licenses.asl20;
            sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
            platforms = [ system ];
            mainProgram = "luoke-engine";
          };
        };

        default = self.packages.${system}.luoke-engine;
      };
    };
}
