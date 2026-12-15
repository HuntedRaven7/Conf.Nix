{
  flake.nixosModules.packagesMedia = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      ffmpeg
      imv
      mpv
      swayimg
      yt-dlp
      google-chrome
    ];
  };
}
