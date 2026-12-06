{ config, pkgs, ... }:

let
  themeFile = "${config.home.homeDirectory}/.config/ghostty/theme.conf";
in
{
  programs.ghostty = {
    enable = true;
    enableZshIntegration = true;

    # It's not currently possible to build Ghostty with Nix on macOS due to
    # missing Swift 6 and xcodebuild support in the Nix ecosystem.
    package = with pkgs; if stdenv.hostPlatform.isDarwin then ghostty-bin else ghostty;

    settings = {
      theme = "light:iTerm2 Solarized Light,dark:iTerm2 Solarized Dark";

      # theme.conf overrides this default setting
      window-theme = "dark";

      # Loaded after the theme and window-theme settings above, so the value
      # written by the `theme` package wins. `?` suppresses the error before the
      # file has been created.
      config-file = "?${themeFile}";

      font-family = "Ioskeley Mono Term";
      font-size = 14;

      # split navigation
      keybind = [
        "super+shift+h=goto_split:left"
        "super+shift+j=goto_split:down"
        "super+shift+k=goto_split:up"
        "super+shift+l=goto_split:right"
      ];
    };
  };

  # Installs the `theme` util to switch the terminal theme without touching the
  # system appearance
  home.packages = [ pkgs.theme ];
}
