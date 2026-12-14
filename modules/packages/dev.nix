{
  flake.nixosModules.packagesDev =
    { pkgs, pkgsUnstable, ... }:
    {
      environment.systemPackages =
        (with pkgs; [
          clang
          cmake
          devenv
          direnv
          gcc
          gnumake
          gopls
          jdt-language-server
          just
          libclang
          meson
          nix-direnv
          nixfmt
          ninja
          openjdk
          pkg-config
          ruby
          ruby-lsp
          rust-analyzer
          zls
          zig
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
