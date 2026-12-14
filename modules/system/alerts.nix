{ lib, ... }:

{
  flake.nixosModules.alerts =
    {
      config,
      pkgs,
      ...
    }:
    let
      webhookFile = "/run/secrets/alert-webhook-url";
      jq = lib.getExe pkgs.jq;
      curl = lib.getExe pkgs.curl;

      notify = title: ''
        url=$(cat ${webhookFile} 2>/dev/null || true)
        if [ -z "$url" ]; then
          echo "alert: no webhook configured at ${webhookFile}"
          exit 0
        fi

        payload=$(${jq} -n \
          --arg text "${title} on ${config.networking.hostName}" \
          '{ text: $text }')

        ${curl} -fsS -X POST \
          -H "Content-Type: application/json" \
          --data "$payload" \
          "$url"
      '';
    in
    {
      systemd.services.alert-failure-upgrade = {
        description = "Send an alert when a system upgrade fails";
        serviceConfig.Type = "oneshot";
        script = notify "NixOS upgrade failed";
      };

      systemd.services.alert-failure-backup = {
        description = "Send an alert when a btrfs maintenance job fails";
        serviceConfig.Type = "oneshot";
        script = notify "btrfs maintenance failed";
      };
    };
}
