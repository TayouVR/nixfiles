{ inputs, ... }:
{
  imports = [
    inputs.flake-parts.flakeModules.easyOverlay
  ];

  perSystem =
    { pkgs, inputs', ... }:
    {
      overlayAttrs = {
        # KDE Plasma resolves and caches a .desktop launcher's Exec to the
        # absolute store path of the final binary. gitcomet's `gitcomet` is a
        # makeBinaryWrapper that execv's the internal `.gitcomet-wrapped`, so
        # the cached copy points at the internal binary and goes stale/broken.
        # Point Exec at the stable system-profile path so the resolved launcher
        # keeps working across updates. See KDE bug 505066 (wrapper-execv case).
        gitcomet = pkgs.gitcomet.overrideAttrs (old: {
          postInstall = (old.postInstall or "") + ''
            substituteInPlace $out/share/applications/gitcomet.desktop \
              --replace-fail 'Exec=gitcomet' 'Exec=/run/current-system/sw/bin/gitcomet'
          '';
        });
        local = {
          startvrc = pkgs.callPackage ./startvrc {};
          writeSystemdToggle = pkgs.callPackage ./writeSystemdToggle {};
          xrizer = pkgs.callPackage ./xrizer {};
          vrcx = pkgs.callPackage ./vrcx/package.nix {};
          oscinator = pkgs.callPackage ./oscinator {};
          cbftp = pkgs.cbftp.overrideAttrs (old: {
            version = "1301";
            src = pkgs.fetchurl {
              url = "https://cbftp.glftpd.io/cbftp-r1301.tar.gz";
              hash = "sha256-jdI820Mbb1Okfr2LR4h9szBPb9/u1mTmJ/+cUnInd6o=";
            };
          });
          sablenext = pkgs.callPackage ./sable {};
          unitypackage_extractor = pkgs.callPackage ./unitypackage_extractor {};
          gof2remake = pkgs.callPackage ./gof2remake {};
          proton-gotofinal = pkgs.callPackage ./proton-gotofinal/package.nix {};
          # give unity a lower priority so it doesn't lag as much, and preload
          # the unity-popup-fix shim so hub-launched editors inherit LD_PRELOAD
          # and get their popup windows fixed (miscategorized by KWin)
          unityhub = pkgs.unityhub.overrideAttrs (old: {
            postInstall = (old.postInstall or "") + ''
              mkdir -p $out/bin
              rm -f $out/bin/unityhub
              cat > $out/bin/unityhub <<EOF
              #!${pkgs.runtimeShell}
              export LD_PRELOAD="${inputs'.unity-popup-fix.packages.unity-popupfix}/lib/unity-popupfix.so\''${LD_PRELOAD:+:\$LD_PRELOAD}"
              exec systemd-run --scope --slice=user-background.slice \
                nice -n 10 $out/opt/unityhub/unityhub "\$@"
              EOF
              chmod +x $out/bin/unityhub
            '';
          });
        };
        watchmanPairingAssistant = inputs'.watchman-pairing-assistant.packages.default;
        miband-heartrate-gui = inputs'.miband-heartrate.packages.miband-heartrate-gui;
        miband-heartrate-cli = inputs'.miband-heartrate.packages.miband-heartrate-cli;
        kdePackages = pkgs.kdePackages.overrideScope (
          kdeFinal: kdePrev: {
            plasma-login-manager =
              kdePrev.plasma-login-manager.overrideAttrs (oldAttrs: {
                patches = (oldAttrs.patches or [ ]) ++ [
                  ./0000-just-dont-timeout.patch
                ];
              });
            # Keep pinned launchers as applications:<menuId> instead of the
            # resolved absolute path to a wrapper-internal binary (e.g. NixOS
            # makeWrapper/makeBinaryWrapper apps like gitcomet), which goes
            # stale on updates and bypasses the wrapper's env. See KDE bug 505066.
            plasma-workspace =
              kdePrev.plasma-workspace.overrideAttrs (oldAttrs: {
                patches = (oldAttrs.patches or [ ]) ++ [
                  ./0001-launchertasksmodel-prefer-menuid.patch
                ];
              });
          }
        );
      };
    };
}
