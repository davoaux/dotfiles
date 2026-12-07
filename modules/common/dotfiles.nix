{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.dotfiles.dir = lib.mkOption {
    type = lib.types.str;
    default = "${config.home.homeDirectory}/.dotfiles";
    description = ''
      Absolute path of this repository's checkout. Used for out-of-store
      symlinks (so edits apply without a switch) and for shell aliases.
    '';
  };

  # The pre-push hook runs the flake checks before anything reaches origin.
  config.home.activation.dotfilesGitHooks = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [[ -d "${config.dotfiles.dir}/.git" ]]; then
      run ${pkgs.git}/bin/git -C "${config.dotfiles.dir}" config core.hooksPath .githooks
    fi
  '';
}
