{
  description = "Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    fff.url = "github:dmtrKovalenko/fff";
    fff.inputs.nixpkgs.follows = "nixpkgs";

    mole.url = "github:tw93/Mole";
    mole.inputs.nixpkgs.follows = "nixpkgs";

    llm-agents.url = "github:numtide/llm-agents.nix";
    llm-agents.inputs.nixpkgs.follows = "nixpkgs";

    helix-vim.url = "github:chtenb/helix.vim";
    helix-vim.flake = false;

    # Latest helix version in nixpkgs doesn't contain adaptive themes. We can
    # remove this once a newer release from 25.07.1 is available, now we are
    # tracking master.
    helix.url = "github:helix-editor/helix";
    helix.inputs.nixpkgs.follows = "nixpkgs";
    helix.inputs.rust-overlay.follows = "fff/rust-overlay";
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      self,
      ...
    }:
    let
      lib = import ./lib {
        inherit
          nixpkgs
          home-manager
          self
          ;
      };
      inherit (lib) mkHome;
    in
    {
      formatter = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-darwin" ] (
        system: nixpkgs.legacyPackages.${system}.nixfmt-tree
      );
      homeConfigurations = {
        "tiramisu" = mkHome "arch";
        "K640XDJW5J" = mkHome "work-laptop";
        "flat" = mkHome "desktop";
      };
    };
}
