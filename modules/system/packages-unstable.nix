{
  flake.nixosModules.packagesUnstable = { pkgsUnstable, ... }: {
    # Opt-in unstable packages only. These are deliberately a short list.
    environment.systemPackages = with pkgsUnstable; [
      cargo
      go
      lazygit
      neovim
      nodejs_22
      python3
      rustc
      uv
    ];
  };
}
