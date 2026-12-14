{
  flake.nixosModules.sddmAutologin = {
    services.displayManager = {
      defaultSession = "umbriel";
      autoLogin = {
        enable = true;
        user = "quinn";
      };
    };

    services.displayManager.sddm = {
      enable = true;
      wayland = {
        enable = true;
        compositor = "kwin";
      };
      autoLogin.relogin = true;
      settings.Theme.Current = "breeze";
    };
  };
}
