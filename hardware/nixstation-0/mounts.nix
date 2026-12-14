# Extra local storage, kept separate from the generated hardware config.
{
  fileSystems."/mnt/ssd" = {
    device = "/dev/disk/by-uuid/c792b67c-098f-45e2-92c3-6bba950b23dc";
    fsType = "ext4";
    options = [
      "noatime"
      "nofail"
      "x-systemd.device-timeout=10s"
    ];
  };

  fileSystems."/mnt/hd" = {
    device = "/dev/disk/by-uuid/5cf20e90-94a5-4716-95d9-75a8b7f66420";
    fsType = "ext4";
    options = [
      "noatime"
      "nofail"
      "x-systemd.device-timeout=10s"
    ];
  };
}
