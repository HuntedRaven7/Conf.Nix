{ inputs, self, ... }:

let
  systems = [
    "x86_64-linux"
    "aarch64-linux"
  ];
in
{
  config = {
    inherit systems;

    perSystem = { system, pkgs, ... }: {
      # Validate the deploy-rs node definitions as part of flake checks.
      checks = inputs.deploy-rs.lib.${system}.deployChecks self.deploy;
      # CI packages include the unfree NVIDIA driver, so the per-system
      # package set must allow it before evaluating .#image.
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      formatter = pkgs.nixfmt;
    };
  };
}
