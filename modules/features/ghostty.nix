{
  flake.nixosModules.ghostty = {
    home-manager.users.quinn = {
      xdg.configFile."ghostty/config".source = ../../config/ghostty/config;

      programs.ghostty = {
        enable = true;
        enableBashIntegration = true;
        systemd.enable = true;
      };
    };
  };
}
