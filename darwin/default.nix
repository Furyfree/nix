# nix-darwin settings for the Mac. The ignored local/user.nix sets
# system.primaryUser (README.md).
{
  config,
  lib,
  pkgs,
  ...
}:

let
  user = config.system.primaryUser;
in
{
  imports = [
    ./common.nix
    ./settings.nix
    ./shortcuts.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  # Weekly; a Mac has no boot menu, so age alone decides.
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 14d";
  };

  users.users.${user}.home = "/Users/${user}";

  # Preserve native files displaced by the first Home Manager switch. An
  # existing backup is a conflict to review, never something to overwrite.
  home-manager.backupFileExtension = "before-home-manager";

  # Native user config owns completion initialization and the prompt.
  programs.zsh = {
    enable = true;
    enableGlobalCompInit = false;
    promptInit = "";
  };

  # Homebrew installs apps, fonts and tools but never upgrades or removes
  # them: upgrade in Terminal.app, remove by hand. Fonts go where every
  # account reads them.
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "none";
    };
    caskArgs.fontdir = "/Library/Fonts";
  };

  # Homebrew has none of nh, which switches and cleans as on NixOS,
  # nix-search-tv, which lists packages and options for search, or Tangled's CLI.
  environment.systemPackages = [
    pkgs.nh
    pkgs.nix-search-tv
    pkgs.tangled-cli
  ];
  home-manager.users.${user} = import ./home.nix;
  system.stateVersion = 6;

  # Apply the new settings without a logout where macOS allows it, as System
  # Settings does, and restart Finder for its own; nix-darwin restarts the Dock.
  system.activationScripts.postActivation.text = lib.mkAfter ''
    launchctl asuser "$(id -u -- ${lib.escapeShellArg user})" sudo --user=${lib.escapeShellArg user} -- \
      /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
    killall -qu ${lib.escapeShellArg user} Finder || true
  '';
}
