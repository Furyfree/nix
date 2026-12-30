# Thorium, the e-book reader that opens Nota's locked books, from its official
# release: nixpkgs builds it without the closed plugin those books need.
# ./pins/ holds the version and npin bumps it.
{ lib, pkgs, ... }:

let
  sources = pkgs.callPackage ./pins/_sources/generated.nix { };

  thorium-reader = pkgs.stdenv.mkDerivation {
    inherit (sources.thorium-reader) pname version src;

    nativeBuildInputs = with pkgs; [
      dpkg
      autoPatchelfHook
      makeWrapper
      wrapGAppsHook3
    ];

    # The bundled Electron's libraries.
    buildInputs = with pkgs; [
      (lib.getLib stdenv.cc.cc)
      alsa-lib
      at-spi2-core
      cairo
      cups
      dbus
      expat
      glib
      gtk3
      libdrm
      libgbm
      libx11
      libxcb
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxkbcommon
      libxrandr
      nspr
      nss
      pango
      systemd
    ];

    # Opened at run time.
    runtimeDependencies = with pkgs; [
      libnotify
      libsecret
      systemd
    ];

    # Its own libEGL.so opens the system's, so every file needs this path.
    appendRunpaths = [ "${lib.getLib pkgs.libGL}/lib" ];

    installPhase = ''
      runHook preInstall
      mkdir -p $out/bin
      cp -r opt $out/opt
      cp -r usr/share $out/share
      # The bar finds the icon by the window's app ID, which upstream misnames.
      substituteInPlace $out/share/applications/thorium.desktop \
        --replace-fail /opt/Thorium/thorium thorium \
        --replace-fail StartupWMClass=Thorium StartupWMClass=edrlab-thoriumreader
      runHook postInstall
    '';

    # Thorium quits without a message when any ELECTRON_ variable is set, and
    # desktop.nix sets this one.
    dontWrapGApps = true;
    preFixup = ''
      makeWrapper $out/opt/Thorium/thorium $out/bin/thorium \
        "''${gappsWrapperArgs[@]}" \
        --unset ELECTRON_OZONE_PLATFORM_HINT
    '';

    meta = {
      description = "E-book reader with LCP support";
      homepage = "https://thorium.edrlab.org";
      license = lib.licenses.bsd3;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      mainProgram = "thorium";
      platforms = [ "x86_64-linux" ];
    };
  };
in
{
  environment.systemPackages = [ thorium-reader ];
}
