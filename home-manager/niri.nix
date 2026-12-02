# Niri's live checkout links and Noctalia's Niri settings, for NixOS
# (nixos/niri.nix) and Ubuntu. The machine's monitors and keys come from
# configs/niri/hosts/<host>.kdl.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.lib.workstation) link script;
  host = "niri/hosts/${config.workstation.host}.kdl";
  noctalia = builtins.fromTOML (builtins.readFile ../configs/noctalia/config.toml);
in
{
  options.workstation = {
    host = lib.mkOption {
      type = lib.types.str;
      description = "Picks configs/niri/hosts/<host>.kdl: the hostname on NixOS, a fixed name on Ubuntu.";
    };
    noctaliaPluginsOff = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Noctalia plugins this machine leaves out under Niri.";
    };
    noctaliaTemplates = lib.mkOption {
      type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
      default = { };
      description = "Noctalia user templates only this machine has, beside config.toml's.";
    };
  };

  config = {
    home.file.".local/bin/follow-mini-player".source = script "follow-mini-player";
    home.file.".local/bin/close-overview-on-launch".source = script "close-overview-on-launch";

    # Files, not the folder: Noctalia writes noctalia.kdl beside them.
    xdg.configFile =
      lib.genAttrs
        [
          "niri/config.kdl"
          "niri/conf.d/input.kdl"
          "niri/conf.d/monitors.kdl"
          "niri/conf.d/layout.kdl"
          "niri/conf.d/decoration.kdl"
          "niri/conf.d/window-rules.kdl"
          "niri/conf.d/autostart.kdl"
          "niri/conf.d/keybinds.kdl"
        ]
        (name: {
          source = link name;
        })
      // {
        # Noctalia reads this after config.toml. Its lists replace the earlier
        # ones, so the plugin list is config.toml's without this machine's
        # noctaliaPluginsOff, and the colour templates drop Hyprland's; a change
        # there reaches Niri at the next switch.
        "noctalia/niri.toml".source = (pkgs.formats.toml { }).generate "noctalia-niri.toml" {
          plugins.enabled = lib.subtractLists config.workstation.noctaliaPluginsOff noctalia.plugins.enabled;
          # Each workspace on the bar's monitor as a box of its windows' app
          # icons, in place of the plain numbers; clicking an icon brings that
          # window into view, even one scrolled off screen.
          bar.default.start = [ "taskbar" ];
          widget.taskbar = {
            group_by_workspace = true;
            # Number workspaces by their place on the monitor, 1 to 5 on each,
            # as Hyprland's names do; the host files' workspace names are internal.
            label_source = "id";
            # The number's dot inside each pill, not on its edge; bold, as the
            # small number is hard to read thin.
            workspace_label_placement = "inside";
            font_weight = 700;
          };
          theme.templates = {
            builtin_ids = lib.remove "hyprland" noctalia.theme.templates.builtin_ids;
          }
          // lib.optionalAttrs (config.workstation.noctaliaTemplates != { }) {
            user = config.workstation.noctaliaTemplates;
          };
          # A blurred copy of the wallpaper behind the overview's workspaces;
          # configs/niri/conf.d/window-rules.kdl puts it there.
          backdrop.enabled = true;
          # Starting an app from the launcher leaves the overview.
          shell.niri_overview_close_on_launch_enabled = true;
        };
      }
      // lib.optionalAttrs (builtins.pathExists ../configs/${host}) {
        "niri/host.kdl".source = link host;
      };
  };
}
