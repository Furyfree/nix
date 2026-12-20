# Desktop applications that need no sign-in.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  # Strata replaces Nautilus as the file manager:
  # https://github.com/Furyfree/nix/issues/18. Its FileManager1 service answers
  # "Show in folder". File dialogs stay GTK's, since Strata's chooser handles
  # local files only (strata#176).
  strata = inputs.strata.packages.${pkgs.stdenv.hostPlatform.system}.default;
  # Luciole is tried next to Strata: https://github.com/Furyfree/nix/issues/146.
  # Its FileManager1 service is dropped: dbus-broker finds it through
  # /run/current-system/sw/share before Strata's, so Luciole would take over
  # "Show in folder".
  luciole = inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      rm $out/share/dbus-1/services/dev.noctalia.luciole.FileManager1.service
    '';
  });
  # Flea is tried next to Strata and Luciole: https://github.com/Furyfree/nix/issues/146.
  # Its file-chooser portal and FileManager1 service stay out, so Strata stays
  # the file manager and file dialogs stay GTK's.
  flea = inputs.flea.packages.${pkgs.stdenv.hostPlatform.system}.flea.override {
    installDesktopServices = false;
  };
  # Ardia is tried next to Brave: https://github.com/Furyfree/nix/issues/155.
  ardia = inputs.ardia.packages.${pkgs.stdenv.hostPlatform.system}.default;
  # Chrome-based apps list their contents for computer-use-linux only with this
  # flag. Signal and Fastmail stay without, so other programs cannot read them.
  accessible = pkg: pkg.override { commandLineArgs = "--force-renderer-accessibility"; };
  # Netflix's AV1 video stays black on Wayland with NVIDIA unless Brave skips
  # GPU memory buffers: https://github.com/Furyfree/nix/issues/154.
  brave = pkgs.brave-origin.override {
    commandLineArgs = lib.concatStringsSep " " (
      [ "--force-renderer-accessibility" ]
      ++ lib.optional config.hardware.nvidia.enabled "--disable-gpu-memory-buffer-video-frames"
    );
  };
in
{
  programs = {
    gnome-disks.enable = true;
    # Opens its port 53317 for receiving.
    localsend.enable = true;
    # The headless Chrome T3 Code downloads for its previews.
    nix-ld.libraries = with pkgs; [
      alsa-lib
      at-spi2-core
      dbus
      expat
      glib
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
    ];
    obs-studio.enable = true;
  };

  services = {
    # Phones (MTP), network shares (SMB) and trash for the file manager.
    gvfs.enable = true;
    dbus.packages = [ strata.fileManagerService ];
  };

  environment.systemPackages = with pkgs; [
    strata
    luciole
    flea
    # Flea thumbnails only what a .thumbnailer file declares (video, JPEG, PNG,
    # WebP, HEIC and AVIF here), and reads .tar.* archives through bsdtar.
    ffmpegthumbnailer
    gdk-pixbuf
    webp-pixbuf-loader
    libheif.out # the default output leaves out its .thumbnailer file
    libarchive
    loupe
    gnome-calculator
    celluloid
    pinta
    libreoffice
    (accessible vscode)
    t3code
    brave
    ardia
    signal-desktop
    discord
    spotify
    (accessible obsidian)
    fastmail-desktop
    woeusb
    jetbrains-toolbox
    surfer
  ];

  nixpkgs.config.allowUnfreePackages = [
    "discord"
    "discord-unwrapped"
    "spotify"
    "obsidian"
    "fastmail-desktop"
    "jetbrains-toolbox"
    "vscode"
  ];

  # Surfer's package ships no menu entry; the icon is upstream's own (EUPL-1.2).
  home-manager.sharedModules = [
    {
      xdg.dataFile."icons/hicolor/scalable/apps/surfer.svg".source =
        "${pkgs.surfer.src}/surfer/assets/logo-small.svg";
      xdg.desktopEntries.surfer = {
        name = "Surfer";
        genericName = "Waveform viewer";
        exec = "surfer %f";
        icon = "surfer";
        settings.Keywords = "VCD;waveform;Chisel;Verilog";
      };
    }
  ];
}
