{ inputs, ... }:

{
  flake.nixosModules.flatpak = {
    imports = [ inputs.nix-flatpak.nixosModules.nix-flatpak ];

    services.flatpak = {
      enable = true;

      remotes = [
        {
          name = "flathub";
          location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
        }
        {
          # From https://github.com/flatpark/flatpark docs/users/setup.md
          name = "flatpark";
          location = "https://dl.flatpark.org/flatpark.flatpakrepo";
        }
      ];

      packages = [
        {
          appId = "com.discordapp.Discord";
          origin = "flathub";
        }
        {
          appId = "com.openai.ChatGPT";
          origin = "flatpark";
        }
        {
          appId = "com.anthropic.ClaudeDesktop";
          origin = "flatpark";
        }
      ];

      update.auto = {
        enable = true;
        onCalendar = "daily";
      };
    };
  };
}
