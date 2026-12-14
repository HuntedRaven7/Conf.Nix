{ lib, ... }:

{
  flake.nixosModules.gnomeKeyring = { pkgs, ... }: {
    services.gnome.gnome-keyring.enable = true;

    # The keyring is used by apps and Flatpaks through the Secret portal.
    services.gnome.gcr-ssh-agent.enable = true;

    security.pam.services = {
      login.enableGnomeKeyring = true;
      sddm.enableGnomeKeyring = true;
      sddm-autologin.enableGnomeKeyring = true;
    };

    # SDDM autologin has no password for pam_gnome_keyring to use. This hook
    # unlocks the login keyring from a local secret file after the session
    # starts. Missing secret means it exits successfully and does nothing.
    systemd.user.services.gnome-keyring-unlock = {
      description = "Unlock GNOME Keyring after autologin";
      wantedBy = [ "default.target" ];
      wants = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];

      script = ''
        set -eu

        secret=/run/secrets/gnome-keyring-password
        if [ ! -r "$secret" ]; then
          echo "gnome-keyring-unlock: no secret at $secret; skipping"
          exit 0
        fi

        ${lib.getExe' pkgs.coreutils "sleep"} 2
        ${lib.getExe' pkgs.gnome-keyring "gnome-keyring-daemon"} --unlock < "$secret" || true
      '';
    };
  };
}
