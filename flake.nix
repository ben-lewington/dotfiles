{
  description = "Ben's NixOS and Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ampcode = {
      url = "github:skissue/amp-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      ampcode,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [
          ampcode.overlays.default
        ];

        config.allowUnfreePredicate = pkg:
        builtins.elem (nixpkgs.lib.getName pkg) [
          "amp-cli"
          "amp-desktop"
        ];
      };

      ampShim = pkgs.writeShellScriptBin "amp" ''
        set -euo pipefail
        exec ${pkgs.pnpm}/bin/pnpx @ampcode/cli@latest --ide
      '';

      claudeShim = pkgs.writeShellScriptBin "claude" ''
        set -euo pipefail
        exec ${pkgs.pnpm}/bin/pnpx @anthropic-ai/claude-code@latest
      '';
    in
    {
      nixosConfigurations.pc = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./nix/nixos/configuration.nix
          {
            nix.settings.experimental-features = [
              "nix-command"
              "flakes"
            ];
          }
        ];
      };

      homeConfigurations."ben" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          ./nix/home-manager/home.nix
          {
            home.packages = [
              pkgs.parallel-launcher
              ampShim
              claudeShim
              pkgs.pnpm
              pkgs.nodejs
              pkgs.amp-desktop
            ];
          }
        ];
      };
    };
}
