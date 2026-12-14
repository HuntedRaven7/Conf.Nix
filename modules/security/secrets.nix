{ inputs, ... }:

{
  flake.nixosModules.secrets = {
    imports = [ inputs.sops-nix.nixosModules.sops ];

    sops.age.keyFile = "/home/quinn/.config/sops/age/keys.txt";

    # Secrets are scaffolded but disabled until the placeholder file has been
    # encrypted with sops for this machine's age recipient. Uncomment this block
    # after replacing secrets/nixstation-0.sops.yaml with real encrypted values.
    #
    # sops = {
    #   defaultSopsFile = ../../secrets/nixstation-0.sops.yaml;
    #   validateSopsFiles = true;
    #
    #   secrets = {
    #     "alert-webhook-url" = {
    #       owner = "quinn";
    #       group = "quinn";
    #       mode = "0400";
    #     };
    #     "gnome-keyring-password" = {
    #       owner = "quinn";
    #       group = "quinn";
    #       mode = "0400";
    #     };
    #     "restic-password" = {
    #       owner = "root";
    #       group = "root";
    #       mode = "0400";
    #     };
    #   };
    # };
  };
}
