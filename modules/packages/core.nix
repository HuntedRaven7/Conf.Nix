{
  flake.nixosModules.packagesCore = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      nh

      curl
      eza
      fastfetch
      fd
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
