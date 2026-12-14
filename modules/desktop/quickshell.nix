{ inputs, ... }:

{
  flake.nixosModules.quickshell = { pkgs, ... }: {
    # quickshell.inputs.nixpkgs follows nixpkgs-unstable in flake.nix, so this
    # package is built against the same dependency set as pkgsUnstable.
    environment.systemPackages = [
      inputs.quickshell.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };
}
