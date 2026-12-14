{ inputs, ... }:

{
  config = {
    systems = [
      "x86_64-linux"
      "aarch64-linux"
    ];

    perSystem = { system, pkgs, ... }: {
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
