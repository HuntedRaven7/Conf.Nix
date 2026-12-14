{
  home.stateVersion = "26.11";

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    shellAliases = {
      ll = "eza -lah";
      lg = "lazygit";
      top = "htop";
      ff = "fastfetch";
      nhs = "nh os switch --flake path:/home/quinn/Projects/git/Conf.Nix#nixstation-0";
      nrb = "nhs";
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
