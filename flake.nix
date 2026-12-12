{
  description = "Tayous NixOS system flake";

  inputs = {
    #nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-24.11";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixpkgs-xr = {
      url = "github:nix-community/nixpkgs-xr";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-conf-editor = {
      url = "github:snowfallorg/nixos-conf-editor";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    watchman-pairing-assistant = {
      url = "github:TayouVR/watchman-pairing-assistant";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    openhouse = {
      url = "github:YusufOzmen01/openhouse";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    miband-heartrate = {
      url = "github:TayouVR/miband-heartrate-osc/refactor";
#      inputs.nixpkgs.follows = "nixpkgs";
    };

    sonora.url = "github:sonorahq/sonora";
    claude-desktop.url = "github:tomsch/claude-desktop-nix";

    unity-popup-fix = {
      url = "github:TayouVR/unity-popup-fix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };


  outputs =
    inputs@{
      flake-parts,
      ...
    }:

    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        ./lib
        ./pkgs
        #./modules
        ./homeModules

        ./configs/machine1
        ./configs/machine2
      ];

      systems = [
        "x86_64-linux"
      ];
    };
}
