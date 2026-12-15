{
  inputs,
  pkgs,
  ...
}:

{
  home.stateVersion = "26.11";

  home.file.".inputrc".source = ../config/bash/inputrc;

  xdg.configFile = {
    "nvim/init.lua".source = pkgs.replaceVars ../config/nvim/init.lua {
      lazyNvim = toString inputs."lazy-nvim-source";
      lazyVim = toString inputs."lazy-vim";
    };

    "nvim/lua/plugins.lua".source = ../config/nvim/lua/plugins.lua;
    "starship.toml".source = ../config/starship.toml;
  };

  programs = {
    bash = {
      enable = true;
      enableCompletion = true;

      shellAliases = {
        ls = "eza -lh --group-directories-first --icons=auto";
        lsa = "eza -lah --group-directories-first --icons=auto";
        lt = "eza --tree --level=2 --long --icons --git";
        ".." = "cd ..";
        "..." = "cd ../..";
        cd = "zd";
        ff = "fzf --preview 'bat --style=numbers --color=always {}'";
        fetch = "fastfetch";
        o = "xdg-open";
        g = "git";
        gcm = "git commit -m";
        gcam = "git commit -a -m";
        n = "nvim";
        t = "tmux attach || tmux new -s Work";
        top = "htop";
        nhs = "nh os switch --no-update-lock-file path:/home/quinn/Projects/git/Conf.Nix#nixstation-0";
        nrb = "nhs";
      };

      bashrcExtra = builtins.readFile ../config/bash/extra.bash;
    };

    starship = {
      enable = true;
      enableBashIntegration = true;
    };

    bat = {
      enable = true;
      config = {
        theme = "ansi";
        style = "numbers";
      };
    };

    fzf = {
      enable = true;
      enableBashIntegration = true;
      historyWidget.bash.command = "";
    };

    zoxide = {
      enable = true;
      enableBashIntegration = true;
    };

    atuin = {
      enable = true;
      enableBashIntegration = true;
    };

    neovim.enable = true;

    tmux = {
      enable = true;
      baseIndex = 1;
      escapeTime = 10;
      historyLimit = 50000;
      keyMode = "vi";
      mouse = true;
      prefix = "C-Space";
      terminal = "tmux-256color";
      extraConfig = builtins.readFile ../config/tmux/tmux.conf;
    };

    git = {
      enable = true;
      settings = {
        alias = {
          co = "checkout";
          br = "branch";
          ci = "commit";
          st = "status";
        };
        init.defaultBranch = "main";
        pull.rebase = true;
        push.autoSetupRemote = true;
        diff = {
          algorithm = "histogram";
          colorMoved = "plain";
          mnemonicPrefix = true;
        };
        commit.verbose = true;
        column.ui = "auto";
        branch.sort = "-committerdate";
        tag.sort = "-version:refname";
        rerere = {
          enabled = true;
          autoupdate = true;
        };
      };
    };
  };
}
