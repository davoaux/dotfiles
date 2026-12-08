{ config, lib, ... }:

let
  delta = lib.getExe config.programs.delta.package;
  deltaTui = "${delta} tui";
in
{
  programs = {
    delta = {
      enable = true;

      # Without disabling it we would be using plain delta instead of the tui
      enableGitIntegration = false;
    };

    git = {
      settings = {
        pager = {
          blame = delta;
          diff = deltaTui;
          show = deltaTui;
          log = deltaTui;
        };

        interactive.diffFilter = "${delta} --color-only";
        sequence.editor = "${deltaTui} sequence-editor";

        delta."mouse-support" = true;
      };

      # `theme` writes this file with delta's light/dark colors and matching
      # Solarized syntax theme. Git ignores the include until it exists.
      includes = [
        { path = "${config.xdg.stateHome}/theme/delta.gitconfig"; }
      ];
    };
  };
}
