{
  description = "Description for the project";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    inputs@{ flake-parts, withSystem, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
        "x86_64-darwin"
      ];
      perSystem =
        {
          config,
          self',
          inputs',
          pkgs,
          system,
          ...
        }:
        {
          # Per-system attributes can be defined here. The self' and inputs'
          # module parameters provide easy access to attributes of the same
          # system.
          devShells.default = pkgs.mkShell {
            packages = [
              pkgs.check
              pkgs.neovim
            ];
          };

          packages.default = self'.packages.mgetty;

          packages.mgetty = pkgs.stdenv.mkDerivation (finalAttrs: {
            pname = "mgetty";
            version = "1.2.0";

            src = pkgs.fetchgit {
              url = "git://github.greenie.net/mgetty";
              tag = "mgetty_1_2_0";
              hash = "sha256-zoS+irsAcHHbrz3udrS3OnX52ff+zM69aoYHgKe2vb8=";
            };

            patches = [
              ./0001-Migrate-to-sigaction.patch
            ];

            makeFlags = [ "prefix=$(out)" ];

            buildPhase = "make mgetty";

            installPhase = ''
              mkdir -p $out/{bin,sbin}
              install -c mgetty $out/sbin
            '';

            meta = {
              description = "";
              homepage = "git://github.greenie.net/mgetty";
              license = pkgs.lib.licenses.gpl2Only;
              maintainers = with pkgs.lib.maintainers; [ ];
              mainProgram = "mgetty";
              platforms = pkgs.lib.platforms.all;
            };
          });
        };
      flake = {
        overlays = [
          (
            final: prev:
            withSystem prev.stdenv.hostPlatform.system (
              { config, ... }:
              {
                mgetty = config.packages.mgetty;
              }
            )
          )
        ];
      };
    };
}
