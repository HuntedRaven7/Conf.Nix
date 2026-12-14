{
  flake.nixosModules.packagesStable = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      # nh is provided by inputs.nh.overlays.default in system/nix.nix.
      nh

      # Shell / CLI basics.
      bat
      curl
      eza
      fd
      fzf
      git
      git-lfs
      gnupg
      htop
      btop
      jq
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

      # Build/editor infrastructure from stable. Language toolchains live in
      # packages-unstable.nix so stable remains the system baseline.
      clang
      cmake
      direnv
      gcc
      gnumake
      just
      meson
      nix-direnv
      nixfmt
      ninja
      pkg-config

      # VM/container userland.
      docker
      lima-full
      podman
    ];
  };
}
