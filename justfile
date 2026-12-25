nix_files := "find . -type f -name '*.nix' -not -path './.venv/*' -not -path './.direnv/*' -not -path '*/local/*' -not -path './nixos/pins/_sources/*'"

[private]
default:
    @just --list

# Run every check at the same time
[group('check')]
[parallel]
check: \
    (run "just check-secrets") \
    (run "just check-shell") \
    (run "just check-approve-gh-reads") \
    (run "just check-lua") \
    (run "just check-hyprland") \
    (run "just check-niri") \
    (run "just check-powershell") \
    (run "just lint") \
    (run "just typecheck") \
    (run "just test") \
    (run "just eval") \
    (run "just eval-local")

# Repair what the checks can repair
[group('check')]
fix:
    cd nixos/installer && uv run --locked ruff check --fix .
    cd nixos/installer && uv run --locked ruff format .
    {{ nix_files }} -exec nixfmt {} +
    statix fix
    {{ nix_files }} -exec deadnix --edit {} +

# Look for secrets in the branches' history and in staged and unstaged changes
[group('check')]
check-secrets:
    betterleaks git --no-banner --redact -c .betterleaks.toml --log-opts=--branches .
    betterleaks git --no-banner --redact -c .betterleaks.toml --staged .
    betterleaks git --no-banner --redact -c .betterleaks.toml --pre-commit .

# Parse all native Lua configuration without executing it
[group('check')]
check-lua:
    find configs -type f -name '*.lua' -exec luac -p {} +

# Validate Hyprland settings without starting a desktop or using live state
[group('check')]
check-hyprland:
    scripts/check-hyprland.sh

# Validate Niri settings without starting a desktop
[group('check')]
check-niri:
    scripts/check-niri.sh

# Check that the agents' hook approves only GitHub reads
[group('check')]
check-approve-gh-reads:
    scripts/check-approve-gh-reads.sh

# Lint every shell script, found by its #! line, at warning level
[group('check')]
check-shell:
    git ls-files -z | xargs -0 awk 'FNR == 1 && /^#!.*[/ ](ba|da)?sh( |$)/ { print FILENAME } { nextfile }' | xargs -d '\n' shellcheck -S warning

# Parse the Windows scripts and check the files each Windows profile names
[group('check')]
check-powershell:
    scripts/check-powershell.ps1

# Lint the installer's Python and every Nix file
[group('check')]
lint:
    cd nixos/installer && uv run --locked ruff check .
    cd nixos/installer && uv run --locked ruff format --check .
    {{ nix_files }} -exec nixfmt --check {} +
    statix check
    {{ nix_files }} -exec deadnix --fail {} +

# Type-check the installer's Python
[group('check')]
typecheck:
    cd nixos/installer && uv run --locked basedpyright

# Run the installer's tests
[group('check')]
test:
    cd nixos/installer && uv run --locked pytest

# Evaluate every output, and each NixOS host with its other compositors
[group('check')]
eval:
    scripts/eval.sh

# Evaluate the Mac, Ubuntu and NixOS in WSL with a placeholder user
[group('check')]
eval-local:
    scripts/eval-local.sh

# Build the installer ISO through the ignored result symlink
[group('installer')]
build-iso:
    nix --extra-experimental-features 'nix-command flakes' build --no-write-lock-file --out-link result path:.#nixosConfigurations.installer.config.system.build.isoImage
    @find result/iso -maxdepth 1 -type f -name '*.iso' -print

# Flash the built ISO; Caligula asks which drive to erase and confirms it
[group('installer')]
burn:
    scripts/burn.sh

# Delete the linked ISO build; keep other builds and saved generations
[group('installer')]
clean-iso:
    scripts/clean-iso.sh

# Preview the shared installer wizard without making changes
[group('installer')]
wizard:
    cd nixos/installer && uv run --locked python install.py --dry-run

# Print one check's result and its output together
[private]
run command:
    @out=$({{ command }} 2>&1) || { printf 'FAIL %s\n%s\n' {{ quote(command) }} "$out"; exit 1; }; echo PASS {{ quote(command) }}
