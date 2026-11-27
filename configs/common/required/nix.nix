{
  lib,
  inputs,
  pkgs,
  config,
  self,
  ...
}:

let
  inherit (lib) mkOption types;
  inherit (inputs) nixpkgs-xr sonora claude-desktop;

  cfg = config.tayouflake.nix;
in

{
  options.tayouflake.nix = {
    flakeDir = mkOption {
      type = types.str;
      default = "$HOME/nix";
      example = "/etc/nixos/configuration";
      description = "The location of this flake";
    };
  };

  config = {
    assertions = [
      {
        assertion = cfg.flakeDir != "";
        message = "Flake path must not be empty";
      }
    ];

    nixpkgs.overlays = [
      self.overlays.default
      nixpkgs-xr.overlays.default
      sonora.overlays.default
      claude-desktop.overlays.default
    ];
    nixpkgs.config.allowUnfree = true;

    nix = {
      settings = {
        # Enable experimental features
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        # Increase nix's internal curl download buffer from 64MiB to 500MiB
        download-buffer-size = 524288000;

        # Store optimization
        auto-optimise-store = true;

        # Add alternative binary caches
        substituters = [
          "https://cache.nixos.org/"
          "https://nix-community.cachix.org"
          "https://cache.nixos-cuda.org"
        ];
        trusted-public-keys = [
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
        ];

        # Configure download settings for better reliability
        connect-timeout = 60;  # Increase connection timeout (seconds)
        stalled-download-timeout = 300;  # Increase stalled download timeout (seconds)
        download-attempts = 5;  # Increase number of download attempts

        # Enable more verbose output for troubleshooting
        show-trace = true;
      };

      # Automatic optimization
      optimise.automatic = true;

      # Garbage collection
      gc = {
        automatic = true;
        dates = "daily";
        options = "--delete-older-than 30d";
        persistent = true;
      };

      registry = lib.mapAttrs (_: value: { flake = value; }) inputs;
      nixPath = lib.mapAttrsToList (key: value: "${key}=${value.to.path}") config.nix.registry;
    };

    system = {
      # I don't really use this on my desktop machines, should set this up for my NAS though.
#      autoUpgrade = {
#        enable = true;
#        dates = "02:00";
#        randomizedDelaySec = "45min";
#        persistent = true;
#        flake = "git+file:///home/tayou/nix";
#        flags = [ "-L" ];
#      };

      activationScripts.report-changes = ''
        PATH=$PATH:${lib.makeBinPath [ pkgs.nvd pkgs.nix ]}
        echo " ---  Changes since boot  ---"
        nvd diff /run/booted-system $(ls -dv /nix/var/nix/profiles/system-*-link | tail -1)
        echo " --- Changes from rebuild ---"
        nix --extra-experimental-features 'nix-command' store diff-closures /run/current-system "$systemConfig"
        nvd diff /run/current-system $(ls -dv /nix/var/nix/profiles/system-*-link | tail -1)
        echo " ____________________________"
      '';
    };

    environment.variables.FLAKE_DIR = cfg.flakeDir;

    environment.systemPackages = with pkgs; [
      nixd
      nixpkgs-review
      nixfmt
      nix-output-monitor
      nix-tree
      nvd

      # NixOS configuration editor
      #inputs.nixos-conf-editor.packages.${system}.nixos-conf-editor
    ];

    programs.direnv.enable = true;
  };
}
