{ pkgs, ... }:

let
  utils = import ../lib/utils.nix;
in
{
  imports = utils.modulesFrom [
    "fonts"
    "ghostty"
    "idea"
    "work" # all files within the module except git.nix are commented out
  ];

  home = {
    username = "druizaranda";
    homeDirectory = "/Users/druizaranda";
    packages = with pkgs; [
      gh
    ];
  };
}
