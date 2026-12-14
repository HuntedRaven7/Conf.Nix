{
  flake.nixosModules.environment = {
    environment.sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
      NIXOS_OZONE_WL = "1";
      HISTCONTROL = "ignoreboth";
    };

    services.xserver.xkb.layout = "us";
  };
}
