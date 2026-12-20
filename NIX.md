# Nix Setup

## Layout

```
flake.nix + flake.lock
       │
       ▼  nix profile upgrade axe
~/.nix-profile/bin  ──▶  $PATH
```

- `nix.conf`: enables `nix-command` and `flakes`; symlinked to `~/.config/nix/nix.conf` by `doit.sh`.
- `flake.nix` + `flake.lock`: cross-platform `buildEnv` (`axe-packages`), installed as element `axe` in `~/.nix-profile` (recorded in `~/.nix-profile/manifest.json`).
- Linux daemon: multi-user `nix-daemon.service`, configured in `/etc/nix/nix.conf`, sourced by `/etc/profile.d/nix.sh`, `/etc/bash.bashrc`, `/etc/zshrc`, and `/etc/zsh/zshrc`.

## Packages

Search:

```bash
nix search nixpkgs <name>
```

Install (add package name to `paths` in `flake.nix`, then apply):

```bash
nix profile upgrade axe
```

Remove (delete package name from `paths` in `flake.nix`, then apply):

```bash
nix profile upgrade axe
```

Upgrade all packages:

```bash
nix flake update --flake ~/axe && nix profile upgrade axe
```

Use once without installing:

```bash
nix shell nixpkgs#<pkg>              # subshell with <pkg> on PATH
nix run nixpkgs#<pkg> -- <args>      # run directly
```

## Inspect, Rollback, Cleanup

```bash
nix profile list                     # shows element name (axe) and store path
nix profile diff-closures            # diff versions across generations
nix profile rollback                 # revert to previous generation
nix-collect-garbage -d               # delete old generations and unused store paths
```

## Bootstrap & Maintenance

New machine:

```bash
./doit.sh                            # links nix.conf
nix profile add ~/axe                # installs flake as element 'axe'
```

Upgrade Nix itself (multi-user Linux):

```bash
sudo -i nix upgrade-nix
sudo systemctl daemon-reload && sudo systemctl restart nix-daemon
```

## Notes

- Use `apt` for system services, drivers/kernel, and GPU/desktop GUI apps.
- Git flakes ignore untracked files; run `git add -N <file>` before evaluating new files.
- `warning: Git tree '~/axe' is dirty` is harmless (uncommitted changes).
