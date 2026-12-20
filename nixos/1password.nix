# 1Password app, CLI and SSH agent; 1Password keeps the vault and sign-ins.
{ config, ... }:

{
  programs = {
    _1password.enable = true;
    _1password-gui = {
      enable = true;
      # Unlock the CLI and browser integration with system authentication.
      polkitPolicyOwners = builtins.attrNames config.home-manager.users;
    };
  };

  # 1Password only connects to browsers it knows, so its extension in Ardia
  # needs this to unlock with the app.
  environment.etc."1password/custom_allowed_browsers" = {
    text = "ardia\n";
    mode = "0644";
  };

  nixpkgs.config.allowUnfreePackages = [
    "1password"
    "1password-cli"
  ];
}
