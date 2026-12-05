{
  nixpkgs,
  home-manager,
  inputs,
}:

let
  inherit (nixpkgs) lib;

  # Everything host-specific lives here
  profiles = {
    desktop = {
      system = "aarch64-darwin";
    };

    work-laptop = {
      system = "aarch64-darwin";
      extraModules = [ inputs.homebrew.homeManagerModules.default ];
    };
  };

  # Systems needed by the profiles above
  systems = lib.unique (map (profile: profile.system) (lib.attrValues profiles));

  overlays = [
    inputs.llm-agents.overlays.shared-nixpkgs
    (final: _prev: {
      fff-mcp = inputs.fff.packages.${final.stdenv.hostPlatform.system}.fff-mcp;
      # darwin-only package, evaluated lazily so other systems are unaffected
      mole = inputs.mole.packages.${final.stdenv.hostPlatform.system}.mole;
      # non-flake source tree, consumed as "${pkgs.helix-vim}/helix.idea.vim"
      helix-vim = inputs.helix-vim;
      # helix master for adaptive themes + DEC 2031 support.
      helix = inputs.helix.packages.${final.stdenv.hostPlatform.system}.helix;
      # `theme` toggles Ghostty's light/dark mode (and Helix follows).
      theme = final.callPackage ../pkgs/theme { };
    })
  ];

  pkgsFor = lib.genAttrs systems (
    system:
    import nixpkgs {
      inherit system overlays;
      config.allowUnfree = true;
    }
  );

  # Standalone home-manager configuration, built from the shared base
  # (home/home.nix) plus the host module (home/<hostProfile>.nix)
  mkHome =
    hostProfile:
    let
      profile =
        profiles.${hostProfile}
          or (throw "Unknown host profile: ${hostProfile}");
    in
    home-manager.lib.homeManagerConfiguration {
      pkgs = pkgsFor.${profile.system};
      modules = [
        ../home/home.nix
        ../home/${hostProfile}.nix
      ]
      ++ (profile.extraModules or [ ]);
    };
in
{
  inherit mkHome systems;
}
