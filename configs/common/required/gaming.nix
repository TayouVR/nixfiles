{
  pkgs,
  ...
}:

{
  config = {
    # Steam configuration
    programs.steam = {
      enable = true;
      remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
      dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
      gamescopeSession.enable = true;
      package = pkgs.steamWithMillennium;
#      package = (pkgs.millennium-steam.override { bunDeps.outputHash = "sha256-WdqZqCAXzs7O+SnGD3U9cLnyBSv9psBAamY++/2dIJg="; });

#      package = pkgs.steam.override {
#        extraProfile = ''
#          export OXR_VIEWPORT_SCALE_PERCENTAGE=70
#          export PRESSURE_VESSEL_FILESYSTEMS_RW="$XDG_RUNTIME_DIR/monado_comp_ipc"
#          export XRIZER_CUSTOM_BINDINGS_DIR="/mnt/linuxApps/SteamLibrary/steamapps/common/VRChat/OpenComposite/"
#          unset TZ
#        '';
#      };

      # hidapi is required by Steam's controller firmware updater. Without it
      # Steam logs `ImportError: Unable to load ... libhidapi-hidraw.so` and
      # shows "Failed to update Steam Controller firmware" for the Steam Controller 2026.
      extraPackages = with pkgs; [ hidapi ];
    };
    hardware.steam-hardware.enable = true;

    programs.gamescope = {
      enable = true;
      capSysNice = true;
    };

    # Enable Waydroid for Android app support
    virtualisation.waydroid.enable = true;

    # Gaming-related packages
    environment.systemPackages = with pkgs; [
      protonup-qt

      # Game launchers
      prismlauncher
      modrinth-app
      lutris
      rare
      minigalaxy
      heroic

      # Gaming utilities
      gamemode
      mangohud
      waydroid-helper
      protontricks

      # Wine
      wineWow64Packages.stable
      winetricks
      #bottles

      # Games
      supertux
      supertuxkart
      extremetuxracer
      chromium-bsu
      openarena
      xonotic
      gzdoom
      osu-lazer
      enigma
      space-cadet-pinball
      kdePackages.kpat # solitaire card games
      kdePackages.ksirk # KDE Risk game
      apotris
      mindustry
      #zeroad # depended on ancient SpiderMonkey dep, removed from nixpkgs
      vintagestory
      local.gof2remake
      runelite
      bolt-launcher
      kdePackages.bomber
      kdePackages.granatier
      kdePackages.kapman
      kdePackages.kbounce

      # Modding
      owmods-gui
      #owmods-cli
      limo

      # XR
      #overte

      # BeatSaber
      bs-manager

      # emulators
      # suyu              # switch
      ryubing           # switch
      dolphin-emu       # gamecube wii
      cemu              # wii u
      ruffle            # flash games
      scummvm           # tons of random stuff?
      dosbox
      pcsx2       # PS2
      rpcs3 # PS3
      # TODO: install EKA2L1 https://github.com/EKA2L1/EKA2L1
      # TODO: install freej2me https://github.com/hex007/freej2me

      shipwright        # zelda: ocarina of time pc port
      _2ship2harkinian  # zelda: majoras mask
    ];
  };
}
