{
  flake.nixosModules.users = { pkgs, ... }: {
    programs.bash.enable = true;

    users = {
      # quinn's password is set out-of-band with `passwd quinn`, not in this
      # repo. mutableUsers keeps that password across rebuilds.
      mutableUsers = true;

      users.quinn = {
        isNormalUser = true;
        description = "Quinn";
        home = "/home/quinn";
        createHome = true;
        shell = pkgs.bash;

        # Deliberately no initialPassword/hashedPassword here. Set the password
        # on the machine after installation and never commit it.
        extraGroups = [
          "wheel"
          "networkmanager"
          "docker"
          "libvirtd"
          "kvm"
          "audio"
          "video"
        ];
      };
    };

  };
}
