if [[ $OSTYPE == darwin* && ! -o login ]]; then
  source "$ZDOTDIR/.zprofile"
fi

source "$ZDOTDIR/conf.d/direnv.zsh"
source "$ZDOTDIR/conf.d/mise.zsh"
source "$ZDOTDIR/conf.d/env.zsh"
source "$ZDOTDIR/conf.d/options.zsh"
source "$ZDOTDIR/conf.d/history.zsh"
source "$ZDOTDIR/conf.d/keybindings.zsh"
source "$ZDOTDIR/conf.d/functions.zsh"
source "$ZDOTDIR/conf.d/fzf.zsh"
source "$ZDOTDIR/conf.d/atuin.zsh"
source "$ZDOTDIR/conf.d/prompt.zsh"
source "$ZDOTDIR/conf.d/plugins.zsh"
source "$ZDOTDIR/conf.d/ls.zsh"
source "$ZDOTDIR/conf.d/aliases.zsh"

if [[ -r "$ZDOTDIR/conf.d/noctalia.zsh" ]]; then
  source "$ZDOTDIR/conf.d/noctalia.zsh"
fi

# Private overrides belong outside the checkout and load last.
if [[ -r "$ZDOTDIR/local.zsh" ]]; then
  source "$ZDOTDIR/local.zsh"
fi
