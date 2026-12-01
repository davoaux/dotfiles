{ config, ... }:

{
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };

  # `theme` writes this file with delta's light/dark colors and matching
  # Solarized syntax theme. Git ignores the include until it exists.
  programs.git.includes = [
    { path = "${config.xdg.stateHome}/theme/delta.gitconfig"; }
  ];
}
