{ inputs, ... }:

{
  flake.nixosModules.umbriel = {
    imports = [ inputs.umbriel.nixosModules.default ];

    programs.umbriel.enable = true;

    home-manager.users.quinn = {
      imports = [ inputs.umbriel.homeModules.default ];

      programs.umbriel = {
        enable = true;
        settings = ../../config/umbriel/config.toml;
      };
    };
  };
}
