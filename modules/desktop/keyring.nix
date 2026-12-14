{
  flake.nixosModules.gnomeKeyring = {
    services.gnome.gnome-keyring.enable = true;

    # The keyring is used by apps and Flatpaks through the Secret portal.
    services.gnome.gcr-ssh-agent.enable = true;

    security.pam.services = {
      login.enableGnomeKeyring = true;
      sddm.enableGnomeKeyring = true;
      sddm-autologin.enableGnomeKeyring = true;
    };
  };
}
