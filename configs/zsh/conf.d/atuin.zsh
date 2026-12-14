# After fzf.zsh, so Atuin's Ctrl-R replaces fzf's; Up and Down are bound below.
if command -v atuin >/dev/null 2>&1; then
  () {
    local atuin_source
    atuin_source="$(command atuin init zsh --disable-up-arrow)" || return
    eval "$atuin_source"
  }

  # Up/Down step through this folder's commands from Atuin that start with what
  # is typed, then through zsh's own history, which also holds what Atuin never
  # saved (older commands, lines with a syntax error).
  _folder_history_step() {
    emulate -L zsh
    if [[ -z $BUFFER || $BUFFER != "$_folder_history_shown" ]]; then
      typeset -g _folder_history_typed=$BUFFER
      typeset -gi _folder_history_at=0
      typeset -ga _folder_history=(
        $_folder_history_unparsed
        ${(0Oa)"$(ATUIN_QUERY=$BUFFER atuin search --filter-mode directory \
          --search-mode prefix --cmd-only --print0 --limit 500 2>/dev/null)"}
        ${(v)history}
      )
      # "?" leaves out the typed text itself, so the first Up changes the line.
      _folder_history=(${(Mu)_folder_history:#"$BUFFER"?*})
    fi
    local -i at=$(( _folder_history_at + $1 ))
    (( at < 0 || at > $#_folder_history )) && return
    _folder_history_at=at
    if (( at )); then BUFFER=$_folder_history[at]; else BUFFER=$_folder_history_typed; fi
    typeset -g _folder_history_shown=$BUFFER
    CURSOR=$#BUFFER
  }

  # A line with a syntax error never runs, so Atuin does not save it; offer it
  # first, to fix it.
  _folder_history_add() { typeset -g _folder_history_unparsed=${1%$'\n'} }
  _folder_history_ran() { _folder_history_unparsed= }
  add-zsh-hook zshaddhistory _folder_history_add
  add-zsh-hook preexec _folder_history_ran

  # Compare the line text, not $LASTWIDGET: zsh-autosuggestions runs its own
  # widgets between key presses and resets it.
  folder-history-up() {
    if [[ $LBUFFER == *$'\n'* && ( $BUFFER != "$_folder_history_shown" || $CURSOR -ne $#BUFFER ) ]]; then
      zle up-line
    else
      _folder_history_step 1
    fi
  }
  folder-history-down() {
    if [[ $RBUFFER == *$'\n'* ]]; then zle down-line; else _folder_history_step -1; fi
  }
  zle -N folder-history-up
  zle -N folder-history-down
  bindkey '^[[A' folder-history-up
  bindkey '^[OA' folder-history-up
  bindkey '^[[B' folder-history-down
  bindkey '^[OB' folder-history-down
fi
