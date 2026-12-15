{ lib, ... }:

{
  flake.nixosModules.updates =
    {
      config,
      pkgs,
      ...
    }:
    let
      repoPath = "/home/quinn/Projects/git/Conf.Nix";
      isNixstation = config.networking.hostName == "nixstation-0";
      gitPull = "${lib.getExe pkgs.git} -C ${repoPath} pull --ff-only";
      nh = lib.getExe pkgs.nh;
    in
    {
      # For every other host, rebuild from the already-merged flake.lock at
      # 03:00 UTC. Explicitly disabled on nixstation-0.
      system.autoUpgrade = {
        enable = !isNixstation;
        flake = "path:${repoPath}#${config.networking.hostName}";
        dates = "*-*-* 03:00:00 UTC";
        randomizedDelaySec = 0;
        allowReboot = false;
        flags = [ "--no-update-lock-file" ];
      };

      systemd = {
        services = {
          nixos-upgrade = {
            path = [
              pkgs.git
              pkgs.openssh
            ];
            preStart = lib.mkIf (!isNixstation) ''
              ${gitPull} || true
            '';
            onFailure = [ "alert-failure-upgrade.service" ];
          };

          # nixstation-0 gets updates from the boot pull instead of the nightly
          # timer. The first unit only refreshes flake.lock as quinn, so the
          # repo does not become root-owned.
          nixstation-lock-pull = lib.mkIf isNixstation {
            description = "Pull the auto-merged flake.lock on boot";
            path = [
              pkgs.git
              pkgs.openssh
            ];
            wantedBy = [ "multi-user.target" ];
            wants = [ "network-online.target" ];
            after = [ "network-online.target" ];
            serviceConfig = {
              Type = "oneshot";
              User = "quinn";
              ExecStart = gitPull;
            };
          };

          nixstation-boot-switch = lib.mkIf isNixstation {
            description = "Switch nixstation-0 to the pulled flake.lock";
            onFailure = [ "alert-failure-upgrade.service" ];
            wantedBy = [ "multi-user.target" ];
            wants = [ "network-online.target" ];
            requires = [ "nixstation-lock-pull.service" ];
            after = [
              "network-online.target"
              "nixstation-lock-pull.service"
            ];
            serviceConfig.Type = "oneshot";
            script = ''
              ${nh} os switch --no-update-lock-file path:${repoPath}#nixstation-0
            '';
          };
        };
      };
    };
}
