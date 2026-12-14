{
  flake.nixosModules.packagesAgents = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      gh
      lima-full
      mcp-nixos
      ollama
      omp
      pi-coding-agent
    ];

    # Local agent models with NVIDIA acceleration. Models are pulled with
    # `ollama pull <model>` after the first switch.
    services.ollama = {
      enable = true;
      package = pkgs.ollama-cuda;
    };
  };
}
