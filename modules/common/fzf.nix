{
  config,
  lib,
  pkgs,
  ...
}:

let
  themeDir = "${config.xdg.stateHome}/theme";
in
{
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  # `theme` writes Solarized light/dark colors to this file. fzf reads it on
  # every launch, so existing shells follow a theme change without restarting.
  home.sessionVariables.FZF_DEFAULT_OPTS_FILE = "${themeDir}/fzfrc";

  # fzf fails if FZF_DEFAULT_OPTS_FILE does not exist. Generate it from the
  # saved mode the first time, then leave it alone for `theme` to manage.
  home.activation.fzfThemeFile = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -s "${themeDir}/fzfrc" ]; then
      run ${pkgs.theme}/bin/theme "$(cat "${themeDir}/mode" 2>/dev/null || echo dark)"
    fi
  '';
}
