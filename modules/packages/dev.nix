{
  flake.nixosModules.packagesDev =
    { pkgs, pkgsUnstable, ... }:
    {
      environment.systemPackages =
        (with pkgs; [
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
        ])
        ++ (with pkgsUnstable; [
          atuin
          cargo
          deadnix
          delta
          go
          helix
          lazygit
          neovim
          nix-diff
          nix-output-monitor
          nixd
          nil
          nodejs_22
          nvd
          python3
          rustc
          statix
          uv
          yazi
          zoxide
        ]);
    };
}
