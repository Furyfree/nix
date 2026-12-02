# macOS

The family Mac, through nix-darwin and Homebrew, as the `macos` host. The root
`AGENTS.md` holds the rules that must not break.

## Map

- `default.nix`: nix-darwin, Homebrew and the Home Manager user.
- `common.nix`: the Homebrew apps and command-line tools; a tool there
  mirrors `../home-manager/cli-tools.nix`.
- `settings.nix`, `shortcuts.nix`: macOS settings, the firewall and keyboard
  shortcuts.
- `home.nix`: Home Manager for the Mac, on top of
  `../home-manager/common.nix`.
- `bootstrap.sh`: the first setup; it writes the ignored `local/user.nix`
  with the account.

## Verify

`just eval-local` evaluates the Mac on Linux; a switch needs the Mac.
