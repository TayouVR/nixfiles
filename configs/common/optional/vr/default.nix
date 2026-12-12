{
  imports = [
    ./package-patches.nix

    ./vr.nix
    ./audio.nix
    ./vrchat.nix
    ./wayvr/wayvr.nix

    # ./stardust.nix # not using it right now
    ./monado.nix
    ./openvr.nix
  ];
}
