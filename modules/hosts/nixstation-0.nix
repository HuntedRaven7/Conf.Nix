{ inputs, self, ... }:

{
  flake.nixosConfigurations.nixstation-0 = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit inputs; };

    modules = [
      ../../hardware/nixstation-0/hardware-configuration.nix
      ../../hardware/nixstation-0/mounts.nix
      ../../hardware/nixstation-0/swap.nix
    ]
    ++ (with self.nixosModules; [
      # Generic system modules.
      nix
      users
      environment
      avahi
      packagesCore
      packagesDev
      packagesCloud
      packagesAgents
      packagesMedia
      containers
      libvirt
      updates
      health
      alerts
      hardening
      hardeningAudit
      secrets
      backups
      power
      netbird
      homeManager
      mcpNixos

      # Hardware and desktop session.
      nvidia
      umbriel
      quickshell
      sddmAutologin
      gnomeKeyring
      waylandTools
      mediaFonts
      flatpak
      ghostty
      wshowkeys
      wlogout
      obs
      gaming

      # Host-specific settings.
      ({ pkgs, ... }: {
        networking.hostName = "nixstation-0";
        networking.networkmanager = {
          enable = true;
          wifi.powersave = false;
        };

        boot = {
          kernelPackages = pkgs.linuxPackages_latest;
          loader = {
            systemd-boot.enable = true;
            efi.canTouchEfiVariables = true;
          };
        };

        # Turn on the microcode update requested by the generated config.
        hardware.enableRedistributableFirmware = true;

        time.timeZone = "America/Toronto";
        i18n.defaultLocale = "en_US.UTF-8";

        services.openssh = {
          enable = true;
          settings = {
            PasswordAuthentication = false;
            PermitRootLogin = "no";
          };
        };
        system.stateVersion = "26.11";
      })
    ]);
  };
}
