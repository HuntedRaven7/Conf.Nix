{ inputs, ... }:

{
  flake.nixosModules.umbriel = {
    imports = [ inputs.umbriel.nixosModules.default ];

    programs.umbriel.enable = true;

    home-manager.users.quinn = {
      imports = [ inputs.umbriel.homeModules.default ];

      programs.umbriel = {
        enable = true;
        settings = {
          include.files = [
            "/run/current-system/sw/share/umbriel/effects/border/pulse/effect.toml"
          ];

          general.autostart = [ ];

          appearance.blur.radius = 3;
          effects.border = "pulse";
          layout.gap = 5;
          input.keyboard.numlock_toggle = true;

          keybinds = {
            "Mod+Return" = "spawn ghostty";
            "Mod+D" = "spawn wofi --show drun";
            "Mod+Shift+D" = "spawn wofi --show run";
            "Mod+Q" = "window-close";
            "Mod+Escape" = "session-quit";
            "Mod+Shift+L" = "spawn swaylock";
            "Mod+Shift+E" = "spawn wlogout";
            "Mod+F" = "window-toggle-fullscreen";
            "Mod+O" = "overview-toggle";
            "Print" = "spawn sh -c 'grim - | wl-copy'";
            "Mod+P" = "spawn sh -c 'grim -g \"$(slurp)\" - | wl-copy'";
            "Mod+1" = "workspace-switch --index 1";
            "Mod+2" = "workspace-switch --index 2";
            "Mod+3" = "workspace-switch --index 3";
            "Mod+4" = "workspace-switch --index 4";
            "Mod+5" = "workspace-switch --index 5";
            "Mod+6" = "workspace-switch --index 6";
            "Mod+7" = "workspace-switch --index 7";
            "Mod+8" = "workspace-switch --index 8";
            "Mod+9" = "workspace-switch --index 9";
          };
        };
      };
    };
  };
}
