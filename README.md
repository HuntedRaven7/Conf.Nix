# Conf.Nix

Flake-parts NixOS configuration for `nixstation-0`.

The layout follows the dendritic style: small modules under `modules/` expose
`flake.nixosModules.<name>`, and the host module composes them into a
`nixosConfiguration`. CI modules add flake outputs such as `.#image`.

Before contributing, read [AGENTS.md](AGENTS.md). Operational docs are in
[docs/](docs/README.md), including the
[setup disclosure](docs/SETUP-DISCLOSURE.md), the
[deployment guide](docs/DEPLOYMENT.md), and the
[future additions backlog](docs/FUTURE-ADDITIONS.md).

## Hosts

- `nixstation-0` — desktop/workstation. Boots into an Umbriel Wayland session
  as `quinn` via SDDM autologin. `quinn` has a password, but it is set
  out-of-band with `passwd quinn` and is never stored in this repo.
  `mutableUsers = true` keeps it across rebuilds; passwordless sudo remains
  enabled for the `wheel` group.
- GNOME Keyring is enabled and wired into SDDM/PAM. Manual logins can unlock
  the keyring with the login password. SDDM autologin uses a local unlock hook
  that reads `/run/secrets/gnome-keyring-password`; the service no-ops if that
  secret is absent. The password is never stored in git.
- Interactive shell is bash with Starship, bat/fzf previewing, zoxide, atuin,
  and a compact Git/Ghostty config.

## Package sets

- `nixpkgs` (`nixos-26.11`) is the primary system package set.
- `nixpkgs-unstable` is exposed to NixOS modules as `pkgsUnstable` and is only
  used where a package is explicitly opted in.
- Packages are split into focused modules under `modules/packages/`:
  `core`, `dev`, `cloud`, `agents`, and `media`.

Desktop feature modules under `modules/features/` add Ghostty, wshowkeys,
wlogout, OBS, Steam/gaming, and MCP-NixOS config. Ghostty is managed through
Home Manager; reference modules like Kitty, Otter Launcher, Omnisearch,
Wpaperd, Way-Edges, and Woomer were skipped because they need extra inputs or
compositor-specific configuration.

From MD-2016/dotfiles we took the useful generic pieces: Avahi/mDNS, libvirt
with virt-manager, broader language tooling and LSPs, Wayland-friendly
environment variables, Wi-Fi powersave off, key-only SSH with root login
disabled, and a few shell aliases. We skipped its compositor stacks, Firefox
theme/policies, custom Nixvim setup, and machine-specific scripts.
- `quickshell` follows `nixpkgs-unstable` so its Qt/system dependencies match
  the unstable package set it is installed from.
- `umbriel` deliberately keeps its own upstream `nixpkgs` pin so the upstream
  Cachix binaries remain usable.

## Hardware and stability

- The host runs `pkgs.linuxPackages_latest`.
- NVIDIA uses `hardware.nvidia.branch = "latest"` with open kernel modules.
  Set `hardware.nvidia.open = false` for pre-Turing cards, or `branch =
  "bleeding_edge"` if you want beta drivers.
- `earlyoom`, zram, a 16 GiB `/swapfile`, and a capped `nix-build.slice` keep
  builds/containers from starving the desktop.
- Btrfs scrub, balance, and daily read-only snapshots of `/` and `/home` are
  scheduled; snapshots stay on the encrypted btrfs pool.
- SMART, fstrim, AppArmor, fail2ban, power-profiles-daemon, and
  PipeWire/WirePlumber are enabled.
- Restic backs up home/repo config to `/mnt/hd/backups/nixstation-0` daily.
- A weekly systemd hardening report is written to
  `/var/log/systemd-hardening-audit.json`.
- NetBird runs as a hardened client with routing features enabled. Enroll with
  `netbird up` or `netbird-ui`; a setup key can later be supplied through
  `sops-nix` without committing it.
- Secrets use `sops-nix`; keys are expected at
  `~/.config/sops/age/keys.txt` and are never committed. The secret definitions
  are currently commented out so rebuilds do not require encrypted secrets yet.
- Failed upgrades/backups send an alert. Put a webhook URL in the sops secret
  `/run/secrets/alert-webhook-url`; if it is absent, alerts no-op.

## User tooling

Home Manager manages `quinn`'s bash config, Starship, bat, fzf, zoxide, atuin,
git config, Ghostty, tmux, LazyVim, and aliases. Standalone configs live under
`config/` and are referenced from `home/quinn.nix` and feature modules. LazyVim
is pinned via flake inputs and bootstraps its plugin set through lazy.nvim on
first use. Other CLI tools are installed from the package modules under
`modules/packages/`.

Wayland utilities include grim/slurp/wl-clipboard for screenshots, swayidle +
swaylock for idle locking, swayosd for OSDs, and wofi as the app/run launcher.
Umbriel keybinds use Ghostty for the terminal, wofi for launching apps,
wlogout, swaylock, and the screenshot tools. The full compositor config lives
in `config/umbriel/config.toml`; it configures `DP-1` for 2560x1600@60 at 1.25
scale. Change the connector name there if `umbriel outputs` reports a different
port.

## Containers and agents

- Docker and Podman are both enabled.
- `virtualisation.podman.dockerCompat` is explicitly `false`; no `docker`
  alias is installed, so real Docker CLI usage is unaffected.
- `lima-full` provides `limactl` for agent VMs.
- `mcp-nixos` is installed and a ready-to-paste MCP client config is written to
  `/etc/nixos/mcp-nixos.json`.

## Local cloud-native development

The cloud package set includes kubectl, k9s, Helm, Kustomize, kubectx, Stern,
Kind, OpenTofu, TFLint, terraform-docs, Trivy, Skopeo, Crane, and Cosign. Cloud
provider CLIs are intentionally left out until a provider is selected.

A single-node Kind cluster can be created on demand using the existing Docker
daemon. Its API server is bound to localhost, and no Kubernetes service starts
at boot:

```sh
just k8s-up
kubectl get nodes
just k8s-down
```

The cluster definition is in `config/kind/dev.yaml`. Creating the cluster again
is a no-op while it exists; deleting it removes its containers and workloads.

## Flatpaks

`nix-flatpak` manages system Flatpaks declaratively:

- Flathub: `com.discordapp.Discord`
- Flatpark: `com.openai.ChatGPT`, `com.anthropic.ClaudeDesktop`

The Flatpark input is just its signed `flatpakrepo` URL; the upstream repo does
not need to be a flake input.

## Updates

- `.github/workflows/update-flake-lock.yml` runs at 03:00 UTC and opens a PR
  that is auto-merged. Enable **Allow auto-merge** in the repository settings;
  if branch protection requires approvals, either allow Actions to bypass or
  add an approval rule for the bot.
- On `nixstation-0`, the boot lock-pull/switch services are currently commented
  out while that flow is reworked. Use `nrb` manually until they are restored.
- The 03:00 UTC NixOS auto-upgrade timer is explicitly disabled on
  `nixstation-0`, so this machine is never upgraded by that timer.

For future machines, deploy-rs is configured for three hosts. Run
`just deploy <host>` to deploy one explicitly named host; there is no
`deploy-all`. See [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md).

## CI

- `.github/workflows/build-image.yml` builds `.#image`, generates an SPDX SBOM
  with Syft, scans the SBOM with Grype, uploads SARIF to code scanning, and
  upserts a GitHub issue containing the full CVE log.
- `.github/workflows/checks.yml` runs `nix flake check`, `nixfmt`, `statix`,
  `deadnix`, `actionlint`, and `zizmor`.
- Dependabot keeps GitHub Actions pinned updates flowing in.
- `pr-diff.yml` comments an `nvd` closure diff on flake-lock PRs.
- No Cachix/GHCR action, token, or private binary cache is configured.

## GitHub settings

Enable branch protection on `main` and require these checks before merge:

- `nix flake check`
- `statix`
- `deadnix`
- `nixfmt`
- `actionlint`
- `zizmor`

Also enable **Allow auto-merge** so the flake-lock updater can merge its own
PR after checks pass.

## Usage

```sh
nix flake check
nix build .#nixosConfigurations.nixstation-0.config.system.build.toplevel
nix build .#image

# On the target machine:
sudo nixos-install --flake git@github.com:HuntedRaven7/Conf.Nix#nixstation-0
nh os switch --no-update-lock-file path:/home/quinn/Projects/git/Conf.Nix#nixstation-0
```

Hardware config lives in `hardware/nixstation-0/`. The generated file is
kept verbatim; extra disks are mounted from `mounts.nix` at `/mnt/ssd` and
`/mnt/hd` by UUID with `nofail`, and swap is defined in `swap.nix`. Regenerate
the hardware file if the disk layout changes.

## Why Umbriel stays here

Umbriel is a module input, not a separate repo, because it is only consumed by
this configuration and already publishes `nixosModules.default`. Split it out
only if you want to reuse the same compositor setup from multiple independent
flakes.
