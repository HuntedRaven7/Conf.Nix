{
  flake.nixosModules.netbird = {
    services.netbird = {
      # Backward-compatible single client, named "netbird" on interface wt0.
      enable = true;

      # Needed for Network Resources, Network Routes, and exit-node clients.
      useRoutingFeatures = "client";

      clients.default = {
        port = 51820;
        hardened = true;
        openFirewall = true;
        openInternalFirewall = true;
      };
    };

    # Lets quinn talk to the hardened daemon socket via netbird-ui/netbird.
    users.users.quinn.extraGroups = [ "netbird" ];

    # To auto-enroll this machine, add a sops secret and enable:
    # services.netbird.clients.default.login = {
    #   enable = true;
    #   setupKeyFile = "/run/secrets/netbird/setup-key";
    #   systemdDependencies = [ "sops-install-secrets.service" ];
    # };
  };
}
