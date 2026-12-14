{
  flake.nixosModules.mcpNixos = { pkgs, lib, ... }: {
    environment.systemPackages = [ pkgs.mcp-nixos ];

    # A config snippet for MCP clients that read a JSON file. The package is
    # provided by inputs.mcp-nixos.overlays.default in system/nix.nix.
    environment.etc."nixos/mcp-nixos.json".text =
      builtins.toJSON {
        mcpServers.nixos = {
          command = lib.getExe pkgs.mcp-nixos;
          args = [ ];
        };
      }
      + "\n";
  };
}
