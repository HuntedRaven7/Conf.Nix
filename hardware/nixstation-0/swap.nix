# Extra swap, kept out of the generated hardware-configuration.nix.
{
  # 16 GiB swapfile on the encrypted root filesystem. NixOS 26.11 creates
  # btrfs swapfiles correctly with `btrfs filesystem mkswapfile`.
  swapDevices = [
    {
      device = "/swapfile";
      size = 16384;
    }
  ];

  # zram is used first; the disk swapfile is the fallback for large builds.
  zramSwap = {
    enable = true;
    memoryPercent = 20;
  };

  boot.kernel.sysctl = {
    "vm.swappiness" = 100;
    "vm.page-cluster" = 0;
  };
}
