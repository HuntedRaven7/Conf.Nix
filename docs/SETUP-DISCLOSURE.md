# Setup Disclosure

This document describes what this repository changes when applied to
`nixstation-0`, and what it intentionally does not do.

## Scope

Applying this configuration to a machine will configure a NixOS workstation
named `nixstation-0` with an encrypted Btrfs root, an Umbriel Wayland session,
SDDM autologin, container runtimes, VM tooling, development tools, and
automated update/CI workflows.

It is not a server configuration. Server hosts are intentionally deferred.

## Accounts and access

- User `quinn` is created as a normal user.
- `quinn` has a password, but no password or hash is stored in this repository.
  It is set on the machine with `passwd quinn`; `users.mutableUsers = true`
  keeps it across rebuilds.
- SDDM automatically logs in `quinn`.
- GNOME Keyring is started through PAM so Flatpak portals and apps can use the
  Secret Service. Manual logins unlock it with the login password. SDDM
  autologin uses a local unlock hook that reads
  `/run/secrets/gnome-keyring-password`; if the secret is missing, the hook
  does nothing and the keyring may still prompt.
- The default shell is bash, configured through Home Manager with Starship,
  bat, fzf, zoxide, and atuin.
- `quinn` is in `wheel`, `networkmanager`, `docker`, `libvirtd`, `kvm`,
  `audio`, and `video`.
- Passwordless sudo is enabled for `wheel`.
- SSH is enabled with password authentication disabled and root login denied.
- No SSH public keys are committed.

Security implication: anyone with local console access gets an automated
desktop session and passwordless sudo through `wheel`. This is intentional for
this workstation but should not be copied to a server.

## Network and external services

- NetBird runs as a hardened client with routing features enabled. No setup key
  is committed.
- Avahi/mDNS is enabled and opens UDP 5353.
- NetworkManager is enabled with Wi-Fi powersave disabled.
- fail2ban and AppArmor are enabled.
- Flatpak apps come from Flathub and Flatpark.
- Umbriel is built from upstream `main`; its upstream nixpkgs pin is kept.
- Quickshell is fetched from the upstream git host and follows unstable
  nixpkgs.
- Noctalia Cachix is configured as a read-only public substituter for
  Umbriel artifacts. No private cache credentials are used.

## Updates

- GitHub Actions updates `flake.lock` at 03:00 UTC and opens a PR that is
  auto-merged after checks.
- `nixstation-0` boot pull/switch services are currently commented out while
  that flow is reworked; updates must be applied manually with `nrb`.
- `nixstation-0` is explicitly excluded from the 03:00 UTC NixOS auto-upgrade
  timer, so that timer never updates this machine.
- Host switching always uses `--no-update-lock-file`.

## Storage and maintenance

- Root and `/home` are on encrypted Btrfs.
- `/nix` is a Btrfs subvolume.
- `/mnt/ssd` and `/mnt/hd` are mounted by UUID from ext4 filesystems.
- Daily read-only snapshots of `/` and `/home` are stored under `/.snapshots`.
- Daily restic backups are written to `/mnt/hd/backups/nixstation-0`.
- Monthly Btrfs scrub and balance jobs are scheduled.
- A weekly `systemd-analyze security` report is written to
  `/var/log/systemd-hardening-audit.json`.
- SMART monitoring and fstrim are enabled.
- Disk UUIDs and LUKS UUIDs are present in the public repository. They are not
  credentials, but they do describe this machine's disk layout.

## Containers and virtualization

- Docker and Podman are both enabled.
- `virtualisation.podman.dockerCompat` is disabled; no `docker` alias points to
  Podman.
- Podman's Docker socket compatibility is not enabled.
- Lima, libvirt/QEMU, virt-manager, Docker, and Podman are installed.
- GPU support for containers is configured through the NVIDIA container
  toolkit.
- Kubernetes, OpenTofu, and container supply-chain CLIs are installed.
- `just k8s-up` can create an on-demand, single-node Kind cluster using Docker.
  Its API server binds to localhost; no Kubernetes cluster starts at boot.
- No cloud-provider CLI is installed by default.

## CI and automation

GitHub Actions:

- Builds `.#image`.
- Generates an SPDX SBOM with Syft.
- Scans the SBOM with Grype.
- Uploads SARIF to GitHub code scanning.
- Upserts a GitHub issue containing the full CVE log.
- Comments an `nvd` closure diff on flake-lock PRs.
- Runs Nix, formatting, lint, actionlint, and zizmor checks.

No Cachix, GHCR, or other private binary cache is configured.

## Secrets

No secrets are committed. The sops secret definitions are scaffolded but
commented out, so a normal rebuild does not require encrypted secrets.

- Age private keys stay on the machine.
- NetBird setup keys are not stored.
- Alert webhook URL is expected at `/run/secrets/alert-webhook-url`; if absent,
  alerting no-ops.

## Intentional omissions

- No Noctalia shell.
- No private binary cache.
- No server hosts.
- No committed passwords, SSH keys, setup keys, tokens, or webhook URLs.
- No Podman-to-Docker alias.
- No local flake.lock updates by bots on the workstation.
- No implicit or fleet-wide deployments. deploy-rs nodes are defined for three
  hosts, but `just deploy <host>` always targets one explicitly named host.

## Applying this configuration

On this machine, the normal command is:

```sh
nh os switch --no-update-lock-file path:/home/quinn/Projects/git/Conf.Nix#nixstation-0
```

For first-time installation, replace the generated hardware file with the
target machine's real `nixos-generate-config` output before installing.
