{
  flake.nixosModules.nvidia = {
    # The NixOS NVIDIA module keys off this option to enable the driver.
    services.xserver.videoDrivers = [ "nvidia" ];

    hardware = {
      nvidia = {
        # "latest" = newest of production/new_feature. Use "bleeding_edge"
        # if you also want beta drivers.
        branch = "latest";

        # Recommended for Turing and newer (RTX / GTX 16xx). Set to false
        # for older cards that need the closed kernel modules.
        open = true;

        modesetting.enable = true;
        powerManagement.enable = true;
        nvidiaSettings = true;
      };

      graphics = {
        enable = true;
        enable32Bit = true;
      };

      # GPU support for both container runtimes enabled in containers.nix.
      nvidia-container-toolkit.enable = true;
    };
  };
}
