{
  flake.nixosModules.ghostty = {
    home-manager.users.quinn.programs.ghostty = {
      enable = true;
      enableBashIntegration = true;
      settings = {
        theme = "catppuccin-mocha";
        "font-family" = "JetBrainsMono Nerd Font";
        "font-size" = 11;
        "window-padding-x" = 14;
        "window-padding-y" = 14;
        "confirm-close-surface" = false;
        "mouse-scroll-multiplier" = 0.95;
        "cursor-style" = "block";
        "cursor-style-blink" = false;
        "shell-integration-features" = "no-cursor,ssh-env";
        keybind = [
          "ctrl+shift+enter=new_tab"
          "ctrl+shift+w=close_surface"
          "shift+insert=paste_from_clipboard"
          "control+insert=copy_to_clipboard"
        ];
      };
      systemd.enable = true;
    };
  };
}
