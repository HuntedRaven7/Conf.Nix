{ inputs, ... }:

{
  flake.nixosModules.secrets = {
    imports = [ inputs.sops-nix.nixosModules.sops ];

    sops = {
      age.keyFile = "/home/quinn/.config/sops/age/keys.txt";
      defaultSopsFile = ../../secrets/nixstation-0.sops.yaml;

      # The committed file is a placeholder. Set this back to true once it has
      # been encrypted with sops for this machine's age recipient.
      validateSopsFiles = false;

      secrets = {
        "alert-webhook-url" = {
          owner = "quinn";
          group = "quinn";
          mode = "0400";
        };
        "gnome-keyring-password" = {
          owner = "quinn";
          group = "quinn";
          mode = "0400";
        };
        "restic-password" = {
          owner = "root";
          group = "root";
          mode = "0400";
        };
      };
    };
  };
}
