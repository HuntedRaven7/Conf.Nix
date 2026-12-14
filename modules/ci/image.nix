{ self, lib, ... }:

{
  perSystem = { system, pkgs, ... }:
    lib.optionalAttrs (system == "x86_64-linux") {
      packages.image =
        let
          toplevel = self.nixosConfigurations.nixstation-0.config.system.build.toplevel;
          rev = self.shortRev or self.dirtyShortRev or "dirty";
        in
        pkgs.dockerTools.buildLayeredImage {
          name = "nixstation-0";
          tag = rev;

          # This is a scan-only image of the NixOS system closure; it is not
          # meant to be booted as a normal container.
          contents = [ toplevel ];

          config = {
            Cmd = [ "${toplevel}/bin/switch-to-configuration" "boot" ];
            Env = [ "PATH=${toplevel}/sw/bin" ];
          };
        };
    };
}
