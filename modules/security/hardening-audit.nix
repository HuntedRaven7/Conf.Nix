{ lib, ... }:

{
  flake.nixosModules.hardeningAudit = { pkgs, ... }: {
    systemd.services.systemd-hardening-audit = {
      description = "Write a weekly systemd service hardening report";
      serviceConfig.Type = "oneshot";
      script = ''
        ${lib.getExe' pkgs.coreutils "mkdir"} -p /var/log
        ${lib.getExe' pkgs.systemd "systemd-analyze"} security --json=short \
          > /var/log/systemd-hardening-audit.json
      '';
    };

    systemd.timers.systemd-hardening-audit = {
      description = "Weekly systemd service hardening report";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "weekly";
        Persistent = true;
      };
    };
  };
}
