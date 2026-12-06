{ pkgs, lib, ... }:

let
  ioskeleyMono = pkgs.ioskeley-mono.term;
in
{
  home.packages = [ ioskeleyMono ];

  # On macOS, fontconfig is not used by native apps (including Ghostty).
  # Symlinking into ~/Library/Fonts makes fonts available to CoreText.
  # On Linux, home.packages is enough — fontconfig picks them up automatically.
  home.file = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    "Library/Fonts/ioskeley-mono".source = "${ioskeleyMono}/share/fonts/truetype";
  };
}
