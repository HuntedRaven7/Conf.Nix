{
  flake.nixosModules.packagesCore = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      nh

      bat
      curl
      eza
      fastfetch
      fd
      fzf
      git
      git-lfs
      gnupg
      htop
      btop
      jq
      micro
      openssh
      openssl
      rsync
      ripgrep
      tmux
      tree
      util-linux
      wget
      yq
      zsh
    ];
  };
}
