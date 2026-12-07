# dotfiles

This repository contains configurations for my different computers. They are managed using Nix.

## Install

Run the `bootstrap.sh` script which will clone this repository and setup
[Determinate Nix](https://determinate.systems/nix/) and write follow up
instructions to finish setting up the system.

```
curl -fsSL https://raw.githubusercontent.com/davoaux/dotfiles/refs/heads/main/bootstrap.sh | bash
```

Then pick the profile that matches the machine and switch to it:

```
nix run ~/.dotfiles#home-manager -- switch --flake ~/.dotfiles#flat
```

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
