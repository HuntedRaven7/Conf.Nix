{ inputs, self, ... }:

let
  hostConfig = import ../../config/deploy/hosts.nix;
in
{
  flake.deploy.nodes = builtins.mapAttrs (
    hostName: host:
    {
      hostname = host.address;
      sshUser = host.sshUser or "quinn";
      sshOpts = [
        "-o"
        "BatchMode=yes"
      ];
      # Build locally and copy the closure. The set of three machines is small
      # enough that sequential deployments are preferable to higher concurrency.
      fastConnection = true;
      remoteBuild = false;
      tempPath = "/tmp";

      # NixOS activation uses sudo internally, so deploy into quinn's profile
      # over an unprivileged SSH connection rather than using SSH as root.
      profiles.system = {
        user = "quinn";
        path = inputs.deploy-rs.lib.${host.system or "x86_64-linux"}.activate.nixos self.nixosConfigurations.${hostName};
      };
    }
  ) hostConfig;
}
