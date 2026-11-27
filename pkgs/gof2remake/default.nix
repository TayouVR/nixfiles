{
  lib,
  stdenv,
  fetchurl,
  unzip,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  libX11,
  libXcursor,
  libxext,
  libxi,
  libxrandr,
  libxscrnsaver,
  libGL,
  vulkan-loader,
  alsa-lib,
  libpulseaudio,
  dbus,
  systemd,
  wayland,
  libxkbcommon,
  cairo,
  pango,
  glib,
}:

let
  pname = "gof2remake";
  version = "2026.11.20";

  # The Linux artifact is split into two zip volumes (the combined archive is
  # over GitHub's 2 GB file limit). Joining them with `cat` yields a valid zip.
  part1 = fetchurl {
    url = "https://github.com/JoppieToppie/Galaxy-on-Fire-2-Unity-Remake/releases/download/${version}/GoF2Remake-Linux-${version}.zip.001";
    hash = "sha256-1S4PZRwPH0EhqSwv6hRSFu29rT5ib5Dp2eBhdsIKHZ0=";
  };

  part2 = fetchurl {
    url = "https://github.com/JoppieToppie/Galaxy-on-Fire-2-Unity-Remake/releases/download/${version}/GoF2Remake-Linux-${version}.zip.002";
    hash = "sha256-ZYH2S3OAgnYvRtr143Gwn+JzBaprns+1UKGLl9iNgfM=";
  };

  icon = fetchurl {
    url = "https://media.githubusercontent.com/media/JoppieToppie/Galaxy-on-Fire-2-Unity-Remake/${version}/Assets/UI/AppIcon/icon.png";
    hash = "sha256-Z3Zn9U8UqkXigBoqJIZlKHBMBZozBdO6bcUOwxYNfcU=";
  };

  # The Unity player dlopens its display/audio/input libraries by SONAME, so
  # they have to be on LD_LIBRARY_PATH at runtime (no FHS paths on NixOS).
  #
  # Note: the bundled AMD FSR (FidelityFX) Vulkan plugins under
  # GoF2Remake_Data/Plugins/x86_64 need `libSPIRV-Tools.so`, which nixpkgs'
  # spirv-tools doesn't provide (only `libSPIRV-Tools-shared.so`), so FSR 2+
  # upscaling is unavailable on Linux. The game falls back to STP/FSR 1 and
  # plays fine otherwise.
  runtimeLibs = [
    stdenv.cc.cc.lib # libgcc_s, libstdc++
    stdenv.cc.libc # glibc
    libX11
    libXcursor
    libxext
    libxi
    libxrandr
    libxscrnsaver
    libGL # libGL, libEGL, libGLESv2, libOpenGL
    vulkan-loader
    alsa-lib
    libpulseaudio
    dbus
    systemd # libudev
    wayland # libwayland-client, libwayland-cursor, libwayland-egl
    libxkbcommon
    cairo
    pango
    glib
  ];
in
stdenv.mkDerivation {
  inherit pname version;

  dontUnpack = true;

  nativeBuildInputs = [
    unzip
    makeWrapper
    copyDesktopItems
  ];

  buildPhase = ''
    runHook preBuild

    cat "${part1}" "${part2}" > GoF2Remake.zip
    unzip -q GoF2Remake.zip

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -dm755 "$out/share/gof2remake"
    cp -r GoF2Remake/. "$out/share/gof2remake/"
    chmod +x "$out/share/gof2remake/GoF2Remake.x86_64"

    makeWrapper "$out/share/gof2remake/GoF2Remake.x86_64" "$out/bin/${pname}" \
      --prefix LD_LIBRARY_PATH : "$out/share/gof2remake:${lib.makeLibraryPath runtimeLibs}"

    install -Dm644 "${icon}" "$out/share/icons/hicolor/1024x1024/apps/${pname}.png"

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = pname;
      exec = pname;
      icon = pname;
      desktopName = "Galaxy on Fire 2 Remake";
      comment = "A fan remake of the 2010 space game Galaxy on Fire 2";
      categories = [ "Game" ];
    })
  ];

  meta = with lib; {
    description = "A fan remake of the 2010 space game Galaxy on Fire 2";
    longDescription = ''
      Flight, combat, trading, mining, stations, the bar and the whole story of
      Galaxy on Fire 2, rebuilt in Unity. Unofficial fan project built on the
      original game's assets (© FISHLABS Entertainment GmbH).
    '';
    homepage = "https://github.com/JoppieToppie/Galaxy-on-Fire-2-Unity-Remake";
    license = licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
  };
}
