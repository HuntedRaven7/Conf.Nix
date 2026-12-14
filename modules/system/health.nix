{ lib, ... }:

{
  flake.nixosModules.health = { pkgs, ... }: {
    services.earlyoom.enable = true;

    zramSwap = {
      enable = true;
      memoryPercent = 20;
    };

    services.fstrim.enable = true;

    services.smartd = {
      enable = true;
      autodetect = true;
    };

    # Keep Nix builds from starving the desktop/container workloads.
    nix.settings.max-jobs = 2;
    nix.settings.cores = 4;

    systemd.slices.nix-build = {
      description = "Nix builds, capped so they cannot starve the desktop";
      sliceConfig = {
        MemoryHigh = "8G";
        MemoryMax = "12G";
      };
    };

    systemd.services.nix-daemon.serviceConfig.Slice = "nix-build.slice";

    systemd.services.btrfs-scrub = {
      description = "Scrub mounted btrfs filesystems";
      serviceConfig.Type = "oneshot";
      script = ''
        for mnt in / /home /nix; do
          ${lib.getExe' pkgs.btrfs-progs "btrfs"} scrub start -B "$mnt"
        done
      '';
    };

    systemd.timers.btrfs-scrub = {
      description = "Monthly btrfs scrub";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "monthly";
        Persistent = true;
      };
    };

    systemd.services.btrfs-balance = {
      description = "Rebalance btrfs block groups";
      serviceConfig.Type = "oneshot";
      script = ''
        ${lib.getExe' pkgs.btrfs-progs "btrfs"} balance start -dusage=5 -musage=5 /
      '';
    };

    systemd.timers.btrfs-balance = {
      description = "Monthly btrfs balance";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "monthly";
        Persistent = true;
      };
    };

    # Snapshots stay on the encrypted btrfs pool; the ext4 HD is not a valid
    # btrfs send target. Snapshot / and /home, not /nix.
    systemd.services.btrfs-snapshot = {
      description = "Create read-only btrfs snapshots";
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

    systemd.timers.btrfs-snapshot = {
      description = "Daily btrfs snapshots";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "daily";
        Persistent = true;
      };
    };
  };
}
