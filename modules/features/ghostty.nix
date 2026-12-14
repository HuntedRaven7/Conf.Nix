{
  flake.nixosModules.ghostty = {
    home-manager.users.quinn.programs.ghostty = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        theme = "catppuccin-mocha";
        "font-family" = "JetBrainsMono Nerd Font";
        "font-size" = 11;
        "background-opacity" = 0.92;
        "confirm-close-surface" = false;
        "mouse-scroll" = false;
        "shell-integration-features" = "cursor,sudo,title";
        keybind = [
          "ctrl+shift+enter=new_tab"
          "ctrl+shift+w=close_surface"
          "ctrl+shift+left=goto_split:left"
          "ctrl+shift+right=goto_split:right"
        ];
      };
      systemd.enable = true;
    };
  };
}
