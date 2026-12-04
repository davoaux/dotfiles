{
  nixpkgs,
  home-manager,
  self,
}:

let
  # attribute set containing the host profiles and their used system
  hostProfileToSystem = {
    "desktop" = "aarch64-darwin";
    "work-laptop" = "aarch64-darwin";
  };

  # systems needed by the profiles above
  systems = nixpkgs.lib.unique (builtins.attrValues hostProfileToSystem);

  # Standalone home-manager configuration, built from the shared base
  # (home/home.nix) plus the host module (home/<hostProfile>.nix)
  mkHome =
    hostProfile:
    home-manager.lib.homeManagerConfiguration {
      pkgs = import nixpkgs {
        system = hostProfileToSystem.${hostProfile};
        config.allowUnfree = true;
        overlays = [
          self.inputs.llm-agents.overlays.shared-nixpkgs
          (final: _prev: {
            fff-mcp = self.inputs.fff.packages.${final.stdenv.hostPlatform.system}.fff-mcp;
            # darwin-only package, evaluated lazily so other systems are unaffected
            mole = self.inputs.mole.packages.${final.stdenv.hostPlatform.system}.mole;
            # non-flake source tree, consumed as "${pkgs.helix-vim}/helix.idea.vim"
            helix-vim = self.inputs.helix-vim;
            # helix master for adaptive themes + DEC 2031 support.
            helix = self.inputs.helix.packages.${final.stdenv.hostPlatform.system}.helix;
            # `theme` toggles Ghostty's light/dark mode (and Helix follows).
            theme = final.callPackage ../pkgs/theme { };
          })
        ];
      };
      modules = [
        ../home/home.nix
        ../home/${hostProfile}.nix
      ]
      ++ nixpkgs.lib.optionals (builtins.elem hostProfile [ "work-laptop" ]) [
        self.inputs.homebrew.homeManagerModules.default
      ];
    };
in
{
  inherit mkHome systems;
}
