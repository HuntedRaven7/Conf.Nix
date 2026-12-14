{
  flake.nixosModules.hardening = {
    security.apparmor.enable = true;

    # SSH is key-only in the host module. Fail2ban protects it if the machine
    # ever ends up on an untrusted network.
    services.fail2ban = {
      enable = true;
      ignoreIP = [
        "127.0.0.1/8"
        "::1"
        "10.0.0.0/8"
        "192.168.0.0/16"
      ];
    };
  };
}
