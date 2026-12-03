# Home Manager for every Linux machine, NixOS and Ubuntu: the Noctalia
# desktop's settings, GTK and Qt, the removable-drive mounter, VS Code's Linux
# paths, AirPods through pods. The compositor's half comes from its own module.
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  inherit (config.lib.workstation) link script;
  # imports load before this module's pkgs exists. The fetchers come from
  # nixpkgs itself; the package below is still built with pkgs.
  inherit
    (import ../nixos/pins/_sources/generated.nix {
      inherit (inputs.nixpkgs.legacyPackages.x86_64-linux)
        fetchgit
        fetchurl
        fetchFromGitHub
        dockerTools
        ;
    })
    pods
    ;
in
{
  imports = [ "${pods.src}/packaging/nix/home-manager.nix" ];

  services.pods = {
    enable = true;
    # Built with the Rust that pods' rust-toolchain.toml asks for, until
    # nixpkgs' default catches up.
    package = pkgs.callPackage "${pods.src}/packaging/nix/package.nix" {
      inherit (pkgs.rustPackages_1_100) rustPlatform;
    };
  };

  # The default apps, gh opening the browser in its own systemd unit, and VS
  # Code, which saves its settings itself. Where NixOS and Ubuntu name an app
  # differently, mimeapps.list names both, and the first one installed opens:
  # Strata or Nautilus, NixOS's LibreOffice or Ubuntu's.
  workstation.settingMerges = ''
    merge ${config.xdg.configHome}/mimeapps.list ${../configs/mimeapps.list} ini
    merge ${config.xdg.configHome}/gh/config.yml ${../configs/gh/linux.yml} yaml
    merge ${config.xdg.configHome}/Code/User/settings.json ${../configs/vscode/settings.json} json
  '';

  xdg = {
    # Noctalia loads plugins from here before its own sources.
    dataFile."noctalia/plugins/pods".source = inputs.noctalia-pods;
    desktopEntries = {
      # Replaces the package's entry, which opens in the system's terminal;
      # launch tui opens it in its own Ghostty window, which window rules
      # float and centre, or focuses the one already open.
      btop = {
        name = "btop";
        exec = "launch tui btop";
        icon = "com.github.stsdc.monitor";
      };
    };
    userDirs = {
      enable = true;
      createDirectories = true;
      extraConfig = {
        SCREENSHOTS = "${config.home.homeDirectory}/Pictures/Screenshots";
        WALLPAPERS = "${config.home.homeDirectory}/Pictures/Wallpapers";
        RECORDINGS = "${config.home.homeDirectory}/Videos/Recordings";
      };
    };
    configFile =
      lib.genAttrs
        [
          "zsh/conf.d/noctalia.zsh"
          "noctalia/config.toml"
          "noctalia/stay.sh"
          "noctalia/vscode.toml"
          "noctalia/templates/vscode-output-path.sh"
          "noctalia/templates/strata.toml"
          "noctalia/templates/t3.json"
          "noctalia/assets/profile-picture.jpg"
          "noctalia/assets/profile-picture-circle.svg"
          "udiskie/config.yml"
        ]
        (name: {
          source = link name;
        })
      // {
        "gtk-3.0/settings.ini".source = link "gtk/gtk-3.0/settings.ini";
        "gtk-4.0/settings.ini".source = link "gtk/gtk-4.0/settings.ini";
        "Code/User/keybindings.json".source = link "vscode/keybindings.json";
        # Noctalia's plugin shows the AirPods, so pods' own tray icon stays off;
        # machines without Bluetooth skip the daemon.
        "systemd/user/podsd.service.d/override.conf".text = ''
          [Unit]
          ConditionPathExistsGlob=/sys/class/bluetooth/hci*

          [Service]
          Environment=PODS_TRAY=0
        '';
        # Apple headphones play SBC-XQ, which has a higher bitrate than AAC.
        # WirePlumber keeps a profile picked by hand over this.
        "wireplumber/wireplumber.conf.d/51-airpods-sbc-xq.conf".text = ''
          device.profile.priority.rules = [
            {
              matches = [ { device.vendor.id = "bluetooth:004c" } ]
              actions = { update-props = { priorities = [ "a2dp-sink-sbc_xq", "a2dp-sink" ] } }
            }
          ]
        '';
        # File manager sidebar; bookmarks need absolute paths.
        "gtk-3.0/bookmarks".text =
          lib.concatMapStringsSep "\n"
            (path: "file://${config.home.homeDirectory}/${path} ${baseNameOf path}")
            [
              "Documents"
              "Downloads"
              "Projects"
              "Pictures"
              "Projects/nix"
            ];
      }
      # qtct needs an absolute palette path; Noctalia's Qt template writes the colors.
      // lib.genAttrs [ "qt5ct" "qt6ct" ] (name: {
        target = "${name}/${name}.conf";
        text = ''
          [Appearance]
          color_scheme_path=${config.xdg.configHome}/${name}/colors/noctalia.conf
          custom_palette=true
          icon_theme=Papirus-Dark
          style=Fusion
        '';
      });
  };

  dconf.settings =
    let
      # Show hidden files and folders first; open where the app is working.
      fileChooser = {
        show-hidden = true;
        sort-directories-first = true;
        startup-mode = "cwd";
      };
    in
    {
      # Where Noctalia takes its app icons, GTK 3 its theme, whose colour names
      # Noctalia's GTK template sets, and apps their cursor and middle-click
      # paste, which GNOME turns off by default. NixOS and Ubuntu install the
      # themes.
      "org/gnome/desktop/interface" = {
        icon-theme = "Papirus-Dark";
        gtk-theme = "adw-gtk3-dark";
        cursor-theme = "Bibata-Modern-Ice";
        cursor-size = 24;
        gtk-enable-primary-paste = true;
      };
      "org/gnome/desktop/privacy".remember-recent-files = false;
      "org/gtk/settings/file-chooser" = fileChooser;
      "org/gtk/gtk4/settings/file-chooser" = fileChooser;
    };

  home = {
    file = {
      ".local/bin/launch".source = script "launch";
      ".local/bin/fingerprint".source = script "fingerprint";
      # What xdg-open opens gets a scope of its own, as from Niri's launcher:
      # Ghostty runs as a service, and stopping it took a browser it had
      # started along.
      ".local/bin/xdg-open" = {
        executable = true;
        text = ''
          #!/bin/sh
          for real in /usr/bin/xdg-open /run/current-system/sw/bin/xdg-open; do
            [ -x "$real" ] && break
          done
          exec systemd-run --user --scope --collect --quiet -- "$real" "$@"
        '';
      };
    };
    # Opt out of Toolbox's default autostart before its first launch, then leave
    # the setting to Toolbox.
    activation.jetbrainsToolboxAutostart = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      settings="${config.xdg.dataHome}/JetBrains/Toolbox/.settings.json"
      if [[ ! -e $settings ]]; then
        run install -D -m 0644 /dev/stdin "$settings" <<<'{ "autostart": false }'
      fi
    '';
  };
}
