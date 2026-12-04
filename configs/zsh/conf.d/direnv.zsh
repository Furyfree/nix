if command -v direnv >/dev/null 2>&1; then
  () {
    local direnv_source
    direnv_source="$(command direnv hook zsh)" || return
    eval "$direnv_source"
  }
fi
