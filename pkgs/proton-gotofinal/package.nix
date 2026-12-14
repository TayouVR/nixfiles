{
  lib,
  autoconf,
  fetchFromGitHub,
  fetchzip,
  mkProtonBinDerivation,
  perl,
  python3,
  winePackagesFor,
}:

let
  baseVersion = "11.0-20260609-4";
  wineRevision = "4d96e181b05cd6f69fd7fad3120e283be2e54281";

  wine =
    ((winePackagesFor "wineWow").base.override { ffmpegSupport = false; }).overrideAttrs
      (oldAttrs: {
        pname = "wine-gotofinal";
        version = "11.0-unstable-2026-12-13";
        src = fetchFromGitHub {
          owner = "GotoFinal";
          repo = "wine";
          rev = wineRevision;
          hash = "sha256-PVs8Ujs1TJs/+5PnwlWtdTYJUlXENrHywfOzlJtI1gg=";
        };

        # The stable Wine release patches do not apply to Valve's Proton fork.
        patches = [ ];
        nativeBuildInputs = oldAttrs.nativeBuildInputs ++ [
          autoconf
          perl
          python3
        ];
        postPatch = ''
          export XDG_CACHE_HOME="$TMPDIR/xdg-cache"
          patchShebangs autogen.sh tools/make_requests tools/make_specfiles dlls/winevulkan/make_vulkan
          ./autogen.sh
        '';

        meta = oldAttrs.meta // {
          homepage = "https://github.com/GotoFinal/wine";
          description = "Proton Wine with reduced process-spawn latency";
        };
      });
in
mkProtonBinDerivation (finalAttrs: {
  pname = "proton-gotofinal";
  version = "${baseVersion}-unstable-2026-12-13";
  steamDisplayName = "Proton-GotoFinal";

  variants = {
    "x86_64-linux" = {
      toolName = "proton-rtsp-${baseVersion}";
      src = fetchzip {
        url = "https://github.com/SpookySkeletons/proton-ge-rtsp/releases/download/proton-rtsp-${baseVersion}/proton-rtsp-${baseVersion}.tar.gz";
        hash = "sha256-ENLAPkz6PhqBpGibwjnWJE8NEnUnmoM81IuPQB9Ufoc=";
      };
    };
  };

  # This release's Wine submodule is fe6a2883bbe6, the direct parent of the
  # two GotoFinal commits. Only ntdll's Unix side and kernelbase changed, so
  # retain the matching Proton build and replace just those four modules.
  postInstall = ''
    rm "$steamcompattool/files"
    cp -as "${finalAttrs.src}/files" "$steamcompattool/files"

    for arch in i386 x86_64; do
      chmod u+w \
        "$steamcompattool/files/lib/wine/$arch-unix" \
        "$steamcompattool/files/lib/wine/$arch-windows"

      rm "$steamcompattool/files/lib/wine/$arch-unix/ntdll.so"
      cp "${wine}/lib/wine/$arch-unix/ntdll.so" \
        "$steamcompattool/files/lib/wine/$arch-unix/ntdll.so"

      rm "$steamcompattool/files/lib/wine/$arch-windows/kernelbase.dll"
      cp "${wine}/lib/wine/$arch-windows/kernelbase.dll" \
        "$steamcompattool/files/lib/wine/$arch-windows/kernelbase.dll"
    done
  '';

  passthru = {
    inherit wine;
    wineSourceRevision = wineRevision;
  };

  meta = {
    description = ''
      Proton-RTSP with GotoFinal's Wine process-spawn latency fixes.

      (This is intended for use in the `programs.steam.extraCompatPackages` option only.)
    '';
    homepage = "https://github.com/GotoFinal/wine";
    license = with lib.licenses; [
      bsd3
      lgpl21Plus
    ];
  };
})
