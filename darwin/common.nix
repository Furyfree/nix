# Apps, fonts and command-line tools from Homebrew on the Mac.
_:

{
  homebrew = {
    casks = [
      # Window management, launcher and menu bar
      "thaw@beta"
      "vorssaint"
      "tinycast"
      "itsycal"
      "codexbar"

      # Terminal, editors and development
      "ghostty"
      "zed"
      "visual-studio-code"
      "jetbrains-toolbox"
      "t3-code"

      # AI
      "chatgpt" # never --zap: it deletes ~/.codex
      "claude"
      # Mise installs these elsewhere; Homebrew gives them to every account
      # here.
      "claude-code"
      "codex"

      # Browser and notes
      "brave-origin"
      "obsidian"

      # Office
      "microsoft-word"
      "microsoft-excel"
      "microsoft-powerpoint"
      # The Office casks leave it out, so nothing else patches Office.
      "microsoft-auto-update"

      # Communication and media
      "signal"
      "discord"
      "spotify"
      "iina"
      "obs" # 33.0 or later; 32.x crashes on 27.2
      "photocraft"
      "filmcraft"
      "soundcraft"
      "effectcraft"

      # Games; uncomment to add them back.
      # "steam"
      # "prismlauncher"
      # "battle-net" # Rosetta; run the staged installer yourself

      # Security and network
      "1password"
      "1password-cli"
      "tailscale-app"

      "font-jetbrains-mono-nerd-font" # Ghostty's font
      "font-inter" # Zed's interface font, as on Linux
    ];

    # Command-line tools the shared configs use, as home-manager/cli-tools.nix lists
    # them for NixOS; a tool added there goes here too.
    # macOS and the Command Line Tools provide Git, clangd, clang-format, file,
    # zip and unzip; Nix installs nixd, nh, nix-search-tv and Tangled's CLI, which
    # Homebrew lacks.
    brews = [
      "starship"
      "sheldon"
      "fzf"
      "zoxide"
      "atuin"
      "bat"
      "eza"
      "git-lfs"
      "neovim"
      "tree-sitter-cli" # the CLI; "tree-sitter" is only the library
      "gh"
      "lazygit"
      "btop"
      "fastfetch"
      "yazi"
      "fd"
      "ripgrep"
      "tealdeer"
      "just"
      "yq" # mikefarah's yq, as nixpkgs' yq-go
      "duf"
      "tokei"
      "sevenzip" # installs 7zz, which aliases.zsh maps to 7z
      "unar" # RAR archives: Homebrew dropped unrar
      "poppler"
      "imagemagick"
      "yt-dlp"
      "typst"
      "nmap"
      "gitleaks"
      "ffmpeg"
      "mise"
      # T3 Code runs Node over SSH to show the iPhone simulator on the desktop;
      # SSH commands do not find Mise's.
      "node"
      # python3 for scripts such as ai-workflow's install.py; macOS's own is too
      # old.
      "python"
    ];
  };
}
