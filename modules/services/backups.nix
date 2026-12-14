{ lib, ... }:

{
  flake.nixosModules.backups = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.restic ];

    systemd.services.restic-backup = {
      description = "Restic backup of home and repo config to /mnt/hd";
      onFailure = [ "alert-failure-backup.service" ];
      serviceConfig = {
        Type = "oneshot";
        RequiresMountsFor = [ "/mnt/hd" ];
      };

      script = ''
        set -eu

        password=/run/secrets/restic-password
        if [ ! -r "$password" ]; then
          echo "restic-backup: no secret at $password; skipping"
          exit 0
        fi

        repo=/mnt/hd/backups/nixstation-0
        ${lib.getExe' pkgs.coreutils "mkdir"} -p "$repo"

        export RESTIC_REPOSITORY="$repo"
        export RESTIC_PASSWORD_FILE="$password"

        ${lib.getExe pkgs.restic} init || true
        ${lib.getExe pkgs.restic} backup \
          --one-file-system \
          --exclude /home/quinn/.cache \
          --exclude /home/quinn/.local/share/nvim \
          --exclude /home/quinn/Projects/git/Conf.Nix/result \
          /home/quinn \
          /etc/nixos \
          /home/quinn/Projects/git/Conf.Nix

        ${lib.getExe pkgs.restic} forget --keep-daily 7 --keep-weekly 4 --prune
      '';
    };

    systemd.timers.restic-backup = {
      description = "Daily restic backup";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "daily";
        Persistent = true;
      };
    };
  };
}
