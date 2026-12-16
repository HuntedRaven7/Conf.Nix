# Maintenance

This repository is a flake-parts NixOS configuration. The root `README.md` is
the overview; this document is the operational guide.

## Layout

```text
flake.nix                      inputs + mkFlake
modules/parts.nix              systems and formatter
modules/hosts/                 per-host nixosConfigurations
modules/packages/              package groups
modules/features/              optional desktop/tool features
modules/services/              service modules
modules/system/                core system behavior
hardware/nixstation-0/         generated hardware config + extra mounts
home/quinn.nix                 Home Manager config for quinn
.github/workflows/             CI, lock updates, PR diffs
```

## Normal update flow

Input updates are handled by `.github/workflows/update-flake-lock.yml`:

1. Workflow runs `nix flake update` at 03:00 UTC or on demand.
2. It opens a PR for `flake.lock`.
3. The PR is auto-merged once checks pass.
4. On `nixstation-0`, the boot lock-pull and switch services are currently
   commented out in `modules/system/updates.nix` while that flow is reworked.
   Use `nrb` manually for now:
   ```sh
   nh os switch --no-update-lock-file path:/home/quinn/Projects/git/Conf.Nix#nixstation-0
   ```

The host does not update its own lock. Do not change this unless you want
multiple writers of `flake.lock`.

## Manual updates on the machine

For emergency or manual work:

```sh
cd /home/quinn/Projects/git/Conf.Nix
git pull --ff-only
nh os switch --no-update-lock-file path:/home/quinn/Projects/git/Conf.Nix#nixstation-0
```

Use `nh os test` first if the change is risky.

To intentionally update inputs locally:

```sh
nix flake update
nh os switch --no-update-lock-file path:/home/quinn/Projects/git/Conf.Nix#nixstation-0
```

Commit and push `flake.lock` afterward so the machine and repository do not
drift.

## Adding or changing packages

Package groups are under `modules/packages/`:

- `core.nix` — everyday CLI and system tools
- `dev.nix` — compilers, language servers, editors, Nix tooling
- `cloud.nix` — Kubernetes, OpenTofu, and container supply-chain tooling
- `agents.nix` — CLI agents, MCP, Lima, Ollama
- `media.nix` — media players and download/viewer tools

Keep stable packages in `pkgs` and deliberately unstable packages in
`pkgsUnstable`. Do not silently move the whole system to unstable.

## Adding a feature module

Create `modules/features/<name>.nix` exposing:

```nix
{
  flake.nixosModules.<name> = { pkgs, ... }: {
    # NixOS options
  };
}
```

Then add `<name>` to the module list in `modules/hosts/nixstation-0.nix`.

For Home Manager-only features, set options under:

```nix
home-manager.users.quinn.programs.<name>
```

## Local Kubernetes development

`just k8s-up` creates a single-node Kind cluster named `dev` from
`config/kind/dev.yaml`; running it again leaves an existing cluster untouched.
`just k8s-down` deletes the cluster. Kind uses the existing Docker daemon, so
`quinn` must have an active session with Docker group access. No k3s, Kubernetes
systemd service, or cloud-provider CLI is installed.

The Kind API server listens only on `127.0.0.1`. Add host port mappings to the
Kind config only when a local workload actually requires them. Cluster state is
disposable; do not use it as the only copy of application data.

## Hardware changes

`hardware/nixstation-0/hardware-configuration.nix` is generated and kept
verbatim. If disks change:

```sh
sudo nixos-generate-config --show-hardware-config
```

Replace the generated file with the new output, then review
`hardware/nixstation-0/mounts.nix` for `/mnt/ssd` and `/mnt/hd`.

Do not put secret material in hardware files. Disk UUIDs are intentionally
present and are not secrets, but they are visible in this public repo.

## Secrets

The `quinn` account password is set on the machine with `passwd quinn` and is
not stored in git. `users.mutableUsers = true` is required so rebuilds do not
overwrite it. Do not add `initialPassword`, `hashedPassword`, or a hash file to
the repository.

Other secrets use `sops-nix`, but no actual secrets are committed.

- Age key on the machine: `/home/quinn/.config/sops/age/keys.txt`
- Alert webhook secret path: `/run/secrets/alert-webhook-url`
- Keyring password path: `/run/secrets/gnome-keyring-password`
- Restic password path: `/run/secrets/restic-password`

`secrets/nixstation-0.sops.yaml` is a committed placeholder. The sops secret
block in `modules/security/secrets.nix` is intentionally commented out so a
normal rebuild does not require encrypted secrets.

Before enabling secrets, encrypt the placeholder with `sops` using the age
recipient for `/home/quinn/.config/sops/age/keys.txt`, uncomment the block in
`modules/security/secrets.nix`, set `sops.validateSopsFiles = true`, and
rebuild. Do not commit plaintext values.

The keyring unlock hook and restic backup service read their secrets from
`/run/secrets` and exit harmlessly while those secrets are absent.

Daily restic backups land in `/mnt/hd/backups/nixstation-0`. Check them with:

```sh
sudo RESTIC_PASSWORD_FILE=/run/secrets/restic-password \
  restic -r /mnt/hd/backups/nixstation-0 snapshots
```

The weekly systemd hardening report is at
`/var/log/systemd-hardening-audit.json`.

The alert webhook is optional. If the file is absent, the alert units log and
exit successfully.

To add a new secret:

1. Configure the age recipient in a local sops config outside the repo, or add a
   public recipient config that contains no private key.
2. Add a `sops.secrets.<name>` block in `modules/security/secrets.nix`.
3. Reference `/run/secrets/<name>` from the consuming service.
4. Never commit the plaintext or private key.

## CI

Workflows:

- `checks.yml` — flake, format, lint, action lint, workflow security
- `build-image.yml` — NixOS image, SBOM, CVE scan, SARIF, CVE issue
- `update-flake-lock.yml` — scheduled lock PR
- `pr-diff.yml` — `nvd` closure diff on flake-lock PRs

No Cachix, GHCR, or private binary cache is configured or desired.

GitHub repository settings expected:

- Actions may create/approve pull requests.
- Auto-merge is enabled.
- Branch protection requires the checks listed in the root README.

## Before the first flake rebuild

The installed `/etc/nixos/configuration.nix` does not yet contain this repo's
build limits. Copy `docs/snippets/nix-build-limits.nix` to
`/etc/nixos/nix-build-limits.nix`, add `./nix-build-limits.nix` to the imports
list in `configuration.nix`, and apply it once with plain `nixos-rebuild
switch` before doing the large flake switch. This limits builds to two jobs,
four cores each, a 12 GiB memory cap, enables zram, and creates a 16 GiB
`/swapfile`.

## Rollback

On the machine:

```sh
nh os info
nh os rollback
```

For generation listing and older boots, systemd-boot entries remain available.

## Troubleshooting

### `nix flake check` fails locally

Run with `--no-write-lock-file` while testing, then inspect the exact output:

```sh
nix flake check --all-systems --no-write-lock-file
```

If a flake input changed upstream, run `nix flake update` and review the lock
diff.

### CI lock PR fails

Check:

- Actions workflow permission allows PR creation/approval.
- Auto-merge is enabled.
- Required check names match branch protection.

### Image SBOM fails

The `.#image` output must be an uncompressed docker archive. Keep
`compressor = "none"` in `modules/ci/image.nix`.

### Boot switch fails

Inspect:

```sh
systemctl status nixstation-lock-pull.service
systemctl status nixstation-boot-switch.service
journalctl -u nixstation-lock-pull.service -b
journalctl -u nixstation-boot-switch.service -b
```
