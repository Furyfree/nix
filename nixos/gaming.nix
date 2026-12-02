# Steam with Proton, launchers and game helpers.
{ pkgs, ... }:

{
  programs = {
    # Also enables 32-bit graphics for Proton and older games.
    steam = {
      enable = true;
      protontricks.enable = true;
    };
    gamemode.enable = true;
    gamescope.enable = true;
  };

  # Linux slows each thread that takes a split lock on Intel CPUs; games under
  # Proton and the Windows VM take many. SteamOS turns the slowdown off too.
  boot.kernel.sysctl."kernel.split_lock_mitigate" = 0;

  environment.systemPackages = with pkgs; [
    mangohud
    heroic
    # Epic's own launcher, which Fortnite needs once #143 lands.
    epic-games-launcher
    protonplus
    # Brings its own Java runtimes.
    prismlauncher
    wowup-cf
    # Battle.net through its Wine runner.
    lutris
  ];

  nixpkgs.config.allowUnfreePackages = [
    "epic-games-launcher"
    "steam"
    "steam-unwrapped"
    "wowup-cf"
  ];

  # Replaces Lutris' own shortcut: Wine names Battle.net's window after its
  # .exe, and StartupWMClass gives the bar its icon. Lutris installs the icon.
  home-manager.sharedModules = [
    {
      xdg.desktopEntries.battlenet = {
        name = "Battle.net";
        exec = "env LUTRIS_SKIP_INIT=1 lutris lutris:rungame/battlenet";
        icon = "lutris_battlenet";
        categories = [ "Game" ];
        settings.StartupWMClass = "battle.net.exe";
      };
    }
  ];
}
