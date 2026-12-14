{
  flake.nixosModules.gaming = { pkgs, ... }: {
    programs = {
      steam = {
        enable = true;
        protontricks.enable = true;
        extraCompatPackages = [ pkgs.proton-ge-bin ];
      };
      gamemode.enable = true;
      gamescope.enable = true;
    };

    environment.systemPackages = with pkgs; [
      mangohud
      steam-run
    ];
  };
}
