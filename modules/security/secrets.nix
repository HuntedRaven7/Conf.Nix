{ inputs, ... }:

{
  flake.nixosModules.secrets = {
    imports = [ inputs.sops-nix.nixosModules.sops ];

    # Keys stay outside the repo. Add `sops.secrets.<name>` entries per host
    # once there are actual secrets to deploy.
    sops.age.keyFile = "/home/quinn/.config/sops/age/keys.txt";
  };
}
