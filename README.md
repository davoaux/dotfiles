# dotfiles

This repository contains configurations for my different computers. They are managed using Nix.

## Install

Run the `bootstrap.sh` script which will clone this repository and setup
[Determinate Nix](https://determinate.systems/nix/) and write follow up
instructions to finish setting up the system.

```
curl -fsSL https://raw.githubusercontent.com/davoaux/dotfiles/refs/heads/main/bootstrap.sh | bash
```

Apply the [manual steps](#manual-steps) that the machine needs, then pick the
profile that matches the machine and switch to it:

```
nix run ~/.dotfiles#home-manager -- switch --flake ~/.dotfiles#flat
```

## Manual steps

`home-manager switch` cannot change root-owned system files. Each step below is run once per machine with `sudo`.

### Binary cache for `llm-agents.nix`

Numtide CI builds the packages under `pkgs.llm-agents.*` daily and pushes them to
`https://cache.numtide.com` ([source](https://github.com/numtide/llm-agents.nix#binary-cache)).
Without the cache, nix compiles them locally. Some do not compile on the work laptop:
`herdr-app` fetches its Zig dependencies over TLS, and Zig does not accept the
Cloudflare Gateway certificate (`TlsInitializationFailed`).

The cache has to be configured system-wide. `trusted-users` is `root`, so the daemon
ignores substituters and keys that come from a flake's `nixConfig`, `--option` or
`~/.config/nix/nix.conf` (`ignoring untrusted substituter`).

Determinate Nix reads local settings from `/etc/nix/nix.custom.conf`:

```
grep -q cache.numtide.com /etc/nix/nix.custom.conf || sudo tee -a /etc/nix/nix.custom.conf <<'EOF'
extra-substituters = https://cache.numtide.com
extra-trusted-public-keys = niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=
EOF
sudo launchctl kickstart -k system/systems.determinate.nix-daemon   # macOS
sudo systemctl restart nix-daemon                                   # Linux
```

`nix config show | grep numtide` lists both settings once the daemon has reloaded.
An `llm-agents` package that compiles instead of downloading means this step is
missing on the machine. To remove it, delete the two lines and restart the daemon.

## Checks

This repository pushes directly to `main`, so local checks run before a push
and a GitHub Actions workflow verifies every host afterwards. `.githooks/pre-push`
runs `nix flake check`, `nix fmt -- --ci` and builds the current host's activation
package (based on `hostname -s`), rejecting the push if any of them fail.

The `check` workflow builds every host in `homeConfigurations` on a matching
runner, covering hosts with architectures the local machine cannot build.

## Profiles

Host-specific settings are split across two files:

- `lib/default.nix` defines the profiles themselves, for example `desktop` and
  `work-laptop`. A profile sets the system architecture and any extra modules
  it needs.
- `flake.nix` maps hostnames to those profiles in `homeConfigurations`.

To add a computer:

1. Create `home/<profile>.nix` with its host-specific configuration.
2. Add the profile to `profiles` in `lib/default.nix`.
3. Add the hostname mapping in `homeConfigurations` in `flake.nix`.

You can then switch with `nix run ~/.dotfiles -- switch --flake ~/.dotfiles#<hostname>`,
where `<hostname>` is the key from `homeConfigurations` (`hostname -s` on the
machine usually matches it).
