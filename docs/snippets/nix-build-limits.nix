# Save this file to /etc/nixos/nix-build-limits.nix and add
# ./nix-build-limits.nix to the imports list in configuration.nix.
{ lib, ... }:

{
  nix.settings = {
    max-jobs = 2;
    cores = 4;
    auto-optimise-store = true;
  };

  # 16 GiB disk swapfile plus zram for build spikes.
  swapDevices = [
    {
      device = "/swapfile";
      size = 16384;
    }
  ];

  zramSwap = {
    enable = true;
    memoryPercent = 20;
  };

  boot.kernel.sysctl = {
    "vm.swappiness" = 100;
    "vm.page-cluster" = 0;
  };

  systemd = {
    slices.nix-build = {
      description = "Nix builds, capped so they cannot starve the desktop";
      sliceConfig = {
        MemoryHigh = "10G";
        MemoryMax = "12G";
      };
    };

    services.nix-daemon.serviceConfig = {
      Slice = "nix-build.slice";
      Nice = 5;
      IOSchedulingClass = "best-effort";
      IOSchedulingPriority = lib.mkForce 5;
    };
  };
}
