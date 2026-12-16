# Future Additions

This document is an idea backlog for additions beyond the cloud-native tooling
and deploy-rs work already implemented. Nothing here is enabled or recommended
by default; each item needs a decision about whether it belongs on a
workstation and what maintenance it adds.

## Desktop and developer experience

- **Terminal and editor refinements:** try WezTerm or a different multiplexer
  only if Ghostty/tmux stop meeting a concrete need.
- **Local AI tooling:** Ollama models, Open WebUI, or a local vector store. Keep
  model weights outside version control and expect significant disk/GPU use.
- **Remote desktop access:** RDP/VNC or Tailscale-style remote access. This
  changes the security surface and should not be added casually.
- **Second monitor/profile tooling:** per-location compositor profiles or
  scripts if the machine moves between desks.
- **Notification and calendar integration:** a status bar service for mail,
  calendar, or meeting state, with credentials kept out of the repo.

## Observability and diagnostics

- **System dashboards:** Grafana/Prometheus for local CPU, GPU, disk, and Nix
  build metrics. Prefer running this in Kind or a container rather than adding
  permanent host services.
- **Log aggregation:** Vector, Loki, or a small local log viewer for systemd
  journals.
- **Network diagnostics:** SmokePing, speed-test timers, or DNSSEC/DoH checks if
  troubleshooting becomes recurring.
- **Build observability:** per-derivation timing reports or Prometheus metrics
  from the Nix daemon to identify slow builds.

## Storage and backup improvements

- **Offsite backups:** add a second Restic repository in S3-compatible or B2
  storage, using sops-managed credentials and tested restores.
- **Backup verification:** scheduled restore checks that operate on a temporary
  path and alert on failure.
- **Snapshot retention policy:** automated pruning of Btrfs snapshots with
  explicit retention rules.
- **Encrypted external drives:** LUKS setup and key management for portable
  storage, with recovery material stored out of band.

## Security and hardening

- **Secrets enablement:** move commented sops definitions to real encrypted
  secrets once each host has its own age recipient.
- **Host firewall refinement:** define explicit firewall rules per future
  server host; the workstation currently relies on a simpler model.
- **Auditd or eBPF monitoring:** only if there is a concrete threat model.
- **Automatic security updates:** selectively auto-update security-critical
  packages while keeping the flake lock under manual/CI control.
- **USB/GPU device policies:** restrict device access if the workstation is
  used in shared spaces.

## Networking

- **DNS resolver:** a local resolver such as AdGuard Home or Pi-hole in a
  container, with a clear fallback policy.
- **WireGuard VPN:** an additional personal VPN alongside NetBird, with keys
  stored out of band.
- **Reverse proxy:** Traefik or nginx for local service routing, likely inside
  Kind rather than on the host.
- **mDNS refinement:** publish selected services via Avahi after reviewing
  exposure on each network.

## Infrastructure and automation

- **nixos-anywhere + Disko:** remote installation and disk provisioning for new
  machines, kept separate from routine deploy-rs deployments.
- **Colmena:** parallel fleet deployment only when the number of hosts or
  deployment time justifies it.
- **Home Manager on additional users:** only if more than `quinn` uses a hosted
  machine.
- **Declarative DNS and certificates:** Terraform/OpenTofu modules for DNS
  records and ACME certificates, with provider credentials in sops.
- **CI deployment gate:** require a successful build/check workflow before a
  production deployment is allowed.

## Media and hobbies

- **Home automation dashboard:** a local dashboard for Home Assistant or
  similar services, with network isolation.
- **Music production:** JACK/PipeWire routing tools, plugins, and MIDI utilities.
- **Photography workflow:** RAW processing, color management, and import tools.
- **Game server containers:** Factorio, Minecraft, or similar servers in Podman
  or Kind, kept off the main host network where possible.

## Things to avoid by default

- No Noctalia, per repository constraints.
- No Podman `dockerCompat`.
- No private Cachix, GHCR, or other private binary cache.
- No commits containing passwords, SSH private keys, age private keys, tokens,
  NetBird setup keys, or webhook URLs.
- No automatic upgrades of `nixstation-0`.
- No fleet-wide or implicit deployments.
- No persistent Kubernetes system services on the workstation; use Kind for
  disposable clusters.
- No cloud provider SDKs until a provider is chosen.

## How to propose an addition

1. Identify the concrete problem it solves.
2. Choose the right home: `modules/packages/`, `modules/features/`,
   `modules/services/`, `modules/system/`, or `config/`.
3. Import the module in the host that needs it, not globally by default.
4. Update `README.md`, `docs/`, and the setup disclosure if behavior changes.
5. Run the validation commands in `AGENTS.md`.
6. If it needs new secrets or flake inputs, call that out explicitly before
   implementation.
