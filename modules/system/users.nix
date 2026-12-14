{
  flake.nixosModules.users = { pkgs, ... }: {
    programs.zsh.enable = true;

    users = {
      mutableUsers = false;

      # quinn is passwordless and intentionally has no SSH key in this repo.
      allowNoPasswordLogin = true;

      users.quinn = {
        isNormalUser = true;
        description = "Quinn";
        home = "/home/quinn";
        createHome = true;
        shell = pkgs.zsh;
        ignoreShellProgramCheck = true;

        # Deliberately no initialPassword/hashedPassword. SDDM autologin uses
        # its own passwordless PAM stack; do not bake a password into the repo.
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

    # There is no password for quinn in this config, so wheel stays usable.
    security.sudo.wheelNeedsPassword = false;
  };
}
