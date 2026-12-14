{
  flake.nixosModules.containers = {
    virtualisation.podman = {
      enable = true;

      # Required while Docker is also enabled: a podman "docker" alias would
      # shadow the real Docker CLI. We do not enable dockerSocket either.
      dockerCompat = false;
      defaultNetwork.settings.dns_enabled = true;
    };

    virtualisation.docker.enable = true;

    users.users.quinn.extraGroups = [ "docker" ];
  };
}
