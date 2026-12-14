{ pkgs, ... }:

{
  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    atuin
    deadnix
    delta
    dive
    helix
    lazydocker
    nix-diff
    nix-output-monitor
    nixd
    nil
    nvd
    statix
    yazi
    zoxide
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    shellAliases = {
      ll = "eza -lah";
      lg = "lazygit";
      nrb = "nh os switch --flake path:/home/quinn/Projects/git/Conf.Nix#nixstation-0";
    };
    initContent = ''
      eval "$(zoxide init zsh)"
      eval "$(atuin init zsh)"
    '';
  };

  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
    };
  };
}
