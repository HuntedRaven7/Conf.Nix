{ lib, ... }:

{
  flake.nixosModules.waylandTools = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      grim
      slurp
      swayidle
      swaylock
      swayosd
      wl-clipboard
      wofi
    ];

    home-manager.users.quinn = {
      xdg.configFile = {
        "wofi/config".text = ''
          mode=drun
          show=drun
          allow_images=true
          image_size=32
          prompt=Run
        '';

        "wofi/style.css".text = ''
          window {
            font: "JetBrainsMono Nerd Font 11";
            background-color: #1e1e2e;
            color: #cdd6f4;
            border: 1px solid #89b4fa;
            border-radius: 10px;
          }

          entry {
            padding: 8px;
            margin: 2px;
          }

          entry:selected {
            background-color: #313244;
            color: #cdd6f4;
          }
        '';

        "swaylock/config".text = ''
          font = JetBrainsMono Nerd Font 12
          color = cdd6f4
          inside-color = 1e1e2eff
          ring-color = 89b4faff
          keylet-align = middle
          show-failed-attempts = true
        '';
      };

      systemd.user.services = {
        swayosd-server = {
          Unit = {
            Description = "Wayland OSD server";
            Wants = [ "graphical-session.target" ];
            After = [ "graphical-session.target" ];
          };
          Service = {
            ExecStart = "${pkgs.swayosd}/bin/swayosd-server";
            Restart = "on-failure";
          };
          Install.WantedBy = [ "default.target" ];
        };

        swayidle = {
          Unit = {
            Description = "Lock and suspend on idle";
            Wants = [ "graphical-session.target" ];
            After = [ "graphical-session.target" ];
          };
          Service = {
            ExecStart = "${pkgs.swayidle}/bin/swayidle -w \
              timeout 900 '${pkgs.swaylock}/bin/swaylock -f' \
              timeout 1800 '${pkgs.systemd}/bin/systemctl suspend' \
              before-sleep '${pkgs.swaylock}/bin/swaylock -f'";
            Restart = "on-failure";
          };
          Install.WantedBy = [ "default.target" ];
        };
      };
    };
  };
}
