{ self, lib, ... }:

{
  perSystem =
    { system, pkgs, ... }:
    lib.optionalAttrs (system == "x86_64-linux") {
      apps.syft = {
        type = "app";
        program = lib.getExe pkgs.syft;
        meta.description = "Generate SBOMs from the CI image";
      };

      apps.grype = {
        type = "app";
        program = lib.getExe pkgs.grype;
        meta.description = "Scan SBOMs for CVEs";
      };

      packages.image =
        let
          toplevel = self.nixosConfigurations.nixstation-0.config.system.build.toplevel;
          rev = self.shortRev or self.dirtyShortRev or "dirty";
        in
        pkgs.dockerTools.buildLayeredImage {
          name = "nixstation-0";
          tag = rev;

          # Syft's docker-archive source expects an uncompressed tar.
          compressor = "none";

          # This is a scan-only image of the NixOS system closure; it is not
          # meant to be booted as a normal container.
          contents = [ toplevel ];

          config = {
            Cmd = [
              "${toplevel}/bin/switch-to-configuration"
              "boot"
            ];
            Env = [ "PATH=${toplevel}/sw/bin" ];
          };
        };
    };
}
