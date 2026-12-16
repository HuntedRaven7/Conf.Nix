{
  flake.nixosModules.packagesCloud = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      cosign
      crane
      k9s
      kind
      kubectx
      kubectl
      kubernetes-helm
      kustomize
      opentofu
      skopeo
      stern
      terraform-docs
      tflint
      trivy
    ];
  };
}
