{ inputs, ... }:

{
  flake.nixosModules.nix = {
    nixpkgs.config.allowUnfree = true;

    nixpkgs.overlays = [
      inputs.nh.overlays.default
      inputs.mcp-nixos.overlays.default
    ];

    # Import unstable separately; keep config identical to the stable system
    # where possible so mixing the two does not create surprises.
    _module.args.pkgsUnstable = import inputs.nixpkgs-unstable {
      system = "x86_64-linux";
      config.allowUnfree = true;
      config.allowLicensed = true;
    };

    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
      trusted-users = [
        "root"
        "quinn"
      ];

      # Read-only public cache for Umbriel. CI does not use this.
      extra-substituters = [ "https://noctalia.cachix.org" ];
      extra-trusted-public-keys = [
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      ];
    };

    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };
}
