{
  flake.nixosModules.packagesAgents = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      dive
      gh
      lazydocker
      lima-full
      mcp-nixos
      omp
      pi-coding-agent
    ];
  };
}
