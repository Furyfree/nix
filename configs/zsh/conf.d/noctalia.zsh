# Noctalia writes this file for Bash, so Bash runs it and zsh takes the result.
if [ -r "${XDG_CONFIG_HOME:-$HOME/.config}/fzf/themes/noctalia.sh" ]; then
    export FZF_DEFAULT_OPTS="$(bash -c '. "$1" && printf %s "$FZF_DEFAULT_OPTS"' _ "${XDG_CONFIG_HOME:-$HOME/.config}/fzf/themes/noctalia.sh")"
fi
