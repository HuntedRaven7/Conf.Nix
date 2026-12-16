# Deployment targets. The attribute name must match a nixosConfigurations.<name>
# and normally also an SSH alias or DNS name.
{
  nixstation-0 = {
    address = "nixstation-0";
    system = "x86_64-linux";
  };

  # Template for the next two machines. Keep real addresses in SSH config or
  # DNS; do not put credentials or private keys in this repository.
  nixstation-1 = {
    address = "nixstation-1";
    system = "x86_64-linux";
  };

  nixstation-2 = {
    address = "nixstation-2";
    system = "x86_64-linux";
  };
}
