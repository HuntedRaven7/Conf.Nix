{
  flake.nixosModules.packagesAgents = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      aider-chat
      claude-code
      codex
      gh
      lima-full
      mcp-nixos
      ollama
      opencode
    ];

    # Local agent models with NVIDIA acceleration. Models are pulled with
    # `ollama pull <model>` after the first switch.
    services.ollama = {
      enable = true;
      package = pkgs.ollama-cuda;
    };
  };
}
