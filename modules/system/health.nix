{ lib, ... }:

{
  flake.nixosModules.health = { pkgs, ... }: {
    services = {
      earlyoom.enable = true;
      fstrim.enable = true;
      smartd = {
        enable = true;
        autodetect = true;
      };
    };

    # Keep Nix builds from starving the desktop/container workloads while
    # still allowing moderate parallelism. Swap and zram cover short spikes.
    nix.settings = {
      max-jobs = 2;
      cores = 4;
    };

    systemd = {
      slices.nix-build = {
        description = "Nix builds, capped so they cannot starve the desktop";
        sliceConfig = {
          MemoryHigh = "10G";
          MemoryMax = "12G";
        };
      };

      services = {
        nix-daemon.serviceConfig = {
          Slice = "nix-build.slice";
          Nice = 5;
          IOSchedulingClass = "best-effort";
          IOSchedulingPriority = lib.mkForce 5;
        };

        btrfs-scrub = {
          description = "Scrub mounted btrfs filesystems";
          onFailure = [ "alert-failure-backup.service" ];
          serviceConfig.Type = "oneshot";
          script = ''
            for mnt in / /home /nix; do
              ${lib.getExe' pkgs.btrfs-progs "btrfs"} scrub start -B "$mnt"
            done
          '';
        };

        btrfs-balance = {
          description = "Rebalance btrfs block groups";
          onFailure = [ "alert-failure-backup.service" ];
          serviceConfig.Type = "oneshot";
          script = ''
            ${lib.getExe' pkgs.btrfs-progs "btrfs"} balance start -dusage=5 -musage=5 /
          '';
        };

        # Snapshots stay on the encrypted btrfs pool; the ext4 HD is not a
        # valid btrfs send target. Snapshot / and /home, not /nix.
        btrfs-snapshot = {
          description = "Create read-only btrfs snapshots";
          onFailure = [ "alert-failure-backup.service" ];
          serviceConfig.Type = "oneshot";
          script = ''
            set -euo pipefail
            btrfs=${lib.getExe' pkgs.btrfs-progs "btrfs"}
            dir=/.snapshots/$(date -u +%Y%m%dT%H%M%SZ)
            mkdir -p "$dir"
            "$btrfs" subvolume snapshot -r / "$dir/root"
            "$btrfs" subvolume snapshot -r /home "$dir/home"

            find /.snapshots -mindepth 1 -maxdepth 1 -type d -mtime +30 -print |
              while IFS= read -r old; do
                for sub in "$old"/*; do
                  if [ -d "$sub" ]; then
                    "$btrfs" subvolume delete "$sub" || true
                  fi
                done
                rmdir "$old" || true
              done
          '';
        };
      };

      timers = {
        btrfs-scrub = {
          description = "Monthly btrfs scrub";
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnCalendar = "monthly";
            Persistent = true;
          };
        };

        btrfs-balance = {
          description = "Monthly btrfs balance";
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnCalendar = "monthly";
            Persistent = true;
          };
        };

        btrfs-snapshot = {
          description = "Daily btrfs snapshots";
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnCalendar = "daily";
            Persistent = true;
          };
        };
      };
    };
  };
}
