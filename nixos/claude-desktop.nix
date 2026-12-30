# Anthropic's official Claude Desktop for Linux, from its signed apt
# repository; ./pins/ holds the version and npin bumps it.
{ lib, pkgs, ... }:

let
  sources = pkgs.callPackage ./pins/_sources/generated.nix { };

  claude-desktop = pkgs.stdenv.mkDerivation {
    inherit (sources.claude-desktop) pname version src;

    nativeBuildInputs = with pkgs; [
      dpkg
      autoPatchelfHook
      makeWrapper
    ];

    # The bundled Electron's libraries, after nixpkgs' beekeeper-studio, the
    # package's own Depends, and libseccomp and libcap-ng for Cowork's virtiofsd.
    buildInputs = with pkgs; [
      (lib.getLib stdenv.cc.cc)
      alsa-lib
      at-spi2-atk
      cairo
      cups
      dbus
      expat
      gdk-pixbuf
      glib
      gtk3
      libcap_ng
      libdrm
      libgbm
      libGL
      libnotify
      libseccomp
      libuuid
      libx11
      libxcb
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxkbcommon
      libxrandr
      libxtst
      nspr
      nss
      pango
      pipewire
      vulkan-loader
    ];

    # Opened at run time; without libsecret the sign-in is not saved.
    runtimeDependencies = map lib.getLib [
      pkgs.libsecret
      pkgs.systemdLibs
    ];

    installPhase = ''
      runHook preInstall
      mkdir -p $out/bin
      cp -r usr/lib usr/share $out/
      # Store files cannot be setuid; Electron uses user namespaces instead.
      rm $out/lib/claude-desktop/chrome-sandbox
      # Keep the sign-in in the GNOME keyring rather than in a file Electron
      # leaves unencrypted on unrecognised desktops.
      # --force-renderer-accessibility lists its contents for computer-use-linux.
      makeWrapper $out/lib/claude-desktop/claude-desktop $out/bin/claude-desktop \
        --add-flags "--password-store=gnome-libsecret" \
        --add-flags "--force-renderer-accessibility" \
        --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"
      runHook postInstall
    '';

    preFixup = ''
      patchelf --add-needed libGL.so.1 --add-needed libEGL.so.1 \
        --add-rpath ${lib.makeLibraryPath [ pkgs.libGL ]} \
        $out/lib/claude-desktop/claude-desktop
    '';

    meta = {
      description = "Anthropic's desktop app for Claude";
      homepage = "https://claude.ai/download";
      license = lib.licenses.unfree;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      mainProgram = "claude-desktop";
      platforms = [ "x86_64-linux" ];
    };
  };
in
{
  environment.systemPackages = [ claude-desktop ];
  nixpkgs.config.allowUnfreePackages = [ "claude-desktop" ];
}
