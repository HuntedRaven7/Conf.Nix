# Save this file to /etc/nixos/nix-build-limits.nix and add
# ./nix-build-limits.nix to the imports list in configuration.nix.
{ lib, ... }:

{
  nix.settings = {
    max-jobs = 1;
    cores = 2;
    auto-optimise-store = true;
  };

  systemd = {
    slices.nix-build = {
      description = "Nix builds, capped so they cannot starve the desktop";
      sliceConfig = {
        MemoryHigh = "6G";
        MemoryMax = "8G";
      };
    };

    services.nix-daemon.serviceConfig = {
      Slice = "nix-build.slice";
      Nice = 10;
      IOSchedulingClass = "best-effort";
      IOSchedulingPriority = lib.mkForce 7;
    };
  };
}
