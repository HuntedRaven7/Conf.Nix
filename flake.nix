{
  description = "Flake-parts based NixOS configuration for nixstation-0";

  inputs = {
    # Stable is the primary system package set.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # Unstable is imported separately and used only for selected packages.
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Flake parts + recursive module discovery.
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    # Main branch of Umbriel. Keep its own nixpkgs pin: upstream recommends
    # this so the Noctalia Cachix binaries line up with the built store paths.
    umbriel.url = "github:noctalia-dev/umbriel/main";

    # Quickshell must use the same nixpkgs as the packages it is installed
    # alongside. See modules/desktop/quickshell.nix.
    quickshell = {
      url = "git+https://git.outfoxxed.me/outfoxxed/quickshell";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    mcp-nixos.url = "github:utensils/mcp-nixos";
    nh.url = "github:nix-community/nh";

    # Deployments are pinned to the current stable release and share the same
    # nixpkgs pin as other selected packages.
    deploy-rs = {
      url = "github:serokell/deploy-rs/v1.0.0";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lazy-vim = {
      url = "github:LazyVim/LazyVim";
      flake = false;
    };

    lazy-nvim-source = {
      url = "github:folke/lazy.nvim";
      flake = false;
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ (inputs.import-tree ./modules) ];
    };
}
