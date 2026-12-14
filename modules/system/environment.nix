{
  flake.nixosModules.environment = {
    environment.sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
      SUDO_EDITOR = "nvim";
      BAT_THEME = "ansi";
      MANROFFOPT = "-c";
      MANPAGER = "sh -c 'col -bx | bat -l man -p'";
      NIXOS_OZONE_WL = "1";
      HISTCONTROL = "ignoreboth";
    };

    services.xserver.xkb.layout = "us";
  };
}
