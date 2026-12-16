# Deployment

This repository uses [deploy-rs](https://github.com/serokell/deploy-rs) to
deploy one explicitly named host at a time from `nixstation-0`.

## Prerequisites

On the deploying machine:

- Nix with flakes enabled.
- SSH access to the target as `quinn`, using key authentication.
- Passwordless sudo for `quinn` on the target, as configured by this flake.
- A reachable NixOS configuration named `nixosConfigurations.<host>`.

No `root` SSH login is used or enabled.

## Deploying

```sh
just deploy nixstation-1
```

This runs `nix run deploy-rs -- .#nixstation-1`, which builds locally, copies
the closure to the target, activates the `system` profile, and verifies the
target remains reachable. If confirmation fails, deploy-rs rolls back using the
previous NixOS generation.

For local changes, continue using:

```sh
nrb
```

There is intentionally no `deploy-all` command. Deploy one host at a time so a
bad configuration cannot take every machine out at once. Network or SSH changes
may require passing deploy-rs flags temporarily; see `nix run deploy-rs -- --help`.

Host connection settings live in `config/deploy/hosts.nix`. The attribute name
must match both the flake's NixOS configuration and an SSH alias or DNS name.
Do not store passwords, SSH private keys, API tokens, or age private keys there.

## Adding a machine

1. Add `modules/hosts/<host>.nix` and expose
   `flake.nixosConfigurations.<host>`.
2. Generate and review `hardware/<host>/` with `nixos-generate-config`.
3. Add a matching entry to `config/deploy/hosts.nix`.
4. Define an SSH alias or DNS name with `User quinn`.
5. Verify access with `ssh <host>`.
6. Run `just deploy <host>` once the machine is installed.

New machines can be initially installed with `nixos-install --flake
.<repo>#<host>` from a live USB. Initial remote installation via
`nixos-anywhere` is intentionally a separate future workflow; it is not part of
routine deployment.

## Age keys

Each machine that reads sops secrets needs its own age identity. Generate it on
that machine, outside this repository:

```sh
mkdir -p ~/.config/sops/age && age-keygen -o ~/.config/sops/age/keys.txt
```

Add only the printed **public** recipient (`age1...`) to the sops configuration
when enabling secrets. Never commit `keys.txt`, copy a private key between
machines, or place it in the flake.

## What may happen

These are known failure modes, not expected outcomes:

- **Lock not updated:** `deploy-rs` is declared in `flake.nix` but not yet in
  `flake.lock`. Run `nix flake update` before the first deployment. No age key
  is needed for this.
- **Host not reachable:** DNS/SSH alias mismatch, an offline machine, or a
  changed SSH port causes the connection to fail before activation. Verify with
  `ssh <host>` first.
- **Missing NixOS configuration:** `just deploy <host>` requires a matching
  `nixosConfigurations.<host>`. Adding only a deploy node is not enough.
- **Activation timeout:** slow builds, large closure copies, or a slow disk can
  exceed the activation timeout. Retry once the underlying cause is known.
- **Magic rollback:** a network/SSH change that breaks connectivity can fail the
  post-activation check. deploy-rs then reactivates the previous generation;
  do not disable this for routine deployments.
- **Missing age key:** the first deployment still works because secret
  definitions are commented out. Once sops secrets are enabled, a machine
  without its own `keys.txt` will fail during activation or secret installation.
  Generate the key on that machine and add only its public recipient.
- **Accidental secret exposure:** if a private key or token is ever committed,
  rotate it immediately and rewrite history; deleting the file in a later
  commit is not sufficient.

## Future work

- Add real configurations and hardware files for `nixstation-1` and
  `nixstation-2`; their deploy nodes are currently placeholders.
- Decide whether to keep local builds or enable `remoteBuild` per host when
  their architectures, bandwidth, or substituters justify it.
- Add `nixos-anywhere` plus Disko as a separate, explicit provisioning workflow
  for initial installation. It must not be conflated with routine deployment.
- Move to Colmena only if parallel fleet deployments become necessary.
- Enable sops secrets deliberately per host after their age recipients are
  known.
- Keep the `just deploy <host>` interface stable if the underlying deployment
  tool changes.

## Checks

`nix flake check --all-systems` evaluates deploy-rs deployment checks
(`deploy-schema` and `deploy-activate`) alongside the normal NixOS checks.
