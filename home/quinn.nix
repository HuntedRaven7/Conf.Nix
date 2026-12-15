{
  inputs,
  ...
}:

{
  home.stateVersion = "26.11";

  xdg.configFile = {
    "nvim/init.lua".text = ''
      vim.g.mapleader = " "
      vim.g.maplocalleader = " "

      local lazypath = "${inputs."lazy-nvim-source"}"
      vim.opt.rtp:prepend(lazypath)

      require("lazy").setup({
        spec = {
          { dir = "${inputs."lazy-vim"}", import = "lazyvim.plugins" },
          { import = "plugins" },
        },
        defaults = { lazy = true, version = false },
        install = { colorscheme = { "tokyonight", "habamax" } },
        checker = { enabled = true },
        performance = {
          rtp = {
            disabled = {
              "netrwPlugin",
              "tutor",
              "man",
            },
          },
        },
      })
    '';

    "nvim/lua/plugins.lua".text = ''
      return {
        {
          "LazyVim/LazyVim",
          opts = {
            colorscheme = "tokyonight",
          },
        },
        {
          "folke/tokyonight.nvim",
          opts = {
            style = "night",
            transparent = true,
          },
        },
      }
    '';
  };

  home.file.".inputrc".text = ''
    set meta-flag on
    set input-meta on
    set output-meta on
    set convert-meta off
    set completion-ignore-case on
    set completion-prefix-display-length 2
    set show-all-if-ambiguous on
    set show-all-if-unmodified on
    set mark-symlinked-directories on
    set match-hidden-files off
    set page-completions off
    set completion-query-items 200
    set visible-stats on
    set skip-completed-text on
    set colored-stats on
    set menu-complete-display-prefix on

    "\\e[A": history-search-backward
    "\\e[B": history-search-forward
    "\\e[C": forward-char
    "\\e[D": backward-char
    TAB: menu-complete
    "\\e[Z": menu-complete-backward
  '';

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

      bashrcExtra = ''
        shopt -s histappend
        HISTCONTROL=ignoreboth
        HISTSIZE=32768
        HISTFILESIZE=$HISTSIZE

        eff() {
          local file
          file=$(ff) && [[ -n $file ]] && "$EDITOR" "$file" "$@"
        }

        zd() {
          if (( $# == 0 )); then
            builtin cd ~ || return
          elif [[ -d $1 ]]; then
            builtin cd "$1" || return
          else
            z "$@" || return
            printf " "
            pwd
          fi
        }
      '';
    };

    starship = {
      enable = true;
      enableBashIntegration = true;
      settings = {
        add_newline = true;
        command_timeout = 200;
        format = "[$directory$git_branch$git_status]($style)$character";
        character = {
          error_symbol = "[✗](bold cyan)";
          success_symbol = "[❯](bold cyan)";
        };
        directory = {
          truncation_length = 2;
          truncation_symbol = "…/";
          repo_root_style = "bold cyan";
          repo_root_format = "[$repo_root]($repo_root_style)[$path]($style)[$read_only]($read_only_style) ";
        };
        git_branch = {
          format = "[$branch]($style) ";
          style = "italic cyan";
        };
        git_status = {
          format = "[$all_status]($style)";
          style = "cyan";
          ahead = "⇡\${count} ";
          diverged = "⇕⇡\${ahead_count}⇣\${behind_count} ";
          behind = "⇣\${count} ";
          conflicted = " ";
          up_to_date = " ";
          untracked = "? ";
          modified = " ";
          stashed = "";
          staged = "";
          renamed = "";
          deleted = "";
        };
      };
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
      extraConfig = ''
        set -g status-position top
        set -g status-left "#[fg=black,bg=blue,bold] #S #[default] "
        set -g status-right "#[fg=blue]#{?pane_in_mode,COPY ,}#[fg=brightblack]#h "
        set -g window-status-format "#[fg=brightblack] #I:#W "
        set -g window-status-current-format "#[fg=blue,bold] #I:#W "
        set -g pane-border-style "fg=brightblack"
        set -g pane-active-border-style "fg=blue"
      '';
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
