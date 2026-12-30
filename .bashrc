# Prepend existing directories and keep the first occurrence of each PATH entry.
_path_prepend() {
  local dir prefix=
  for dir in "$@"; do
    [[ -d $dir ]] && prefix+="$dir:"
  done
  PATH="$prefix$PATH"

  local -a parts
  local seen=: out=
  IFS=: read -ra parts <<<"$PATH"
  for dir in "${parts[@]}"; do
    [[ -n $dir && $seen != *":$dir:"* ]] || continue
    seen+="$dir:"
    out+="${out:+:}$dir"
  done
  PATH=$out
}

_path_prepend \
  "$HOME/.local/bin" \
  "$HOME/.cargo/bin" \
  "$HOME/go/bin" \
  "$HOME/google-cloud-sdk/bin" \
  "${KREW_ROOT:-$HOME/.krew}/bin" \
  "${HOMEBREW_PREFIX:=/opt/homebrew}/opt/grep/libexec/gnubin" \
  "$HOMEBREW_PREFIX/opt/curl/bin" \
  "$HOMEBREW_PREFIX/bin" \
  "$HOMEBREW_PREFIX/sbin"

# Use shims when prompt hooks don't run
if command -v mise >/dev/null 2>&1; then
  if [[ $- == *i* ]]; then
    eval "$(mise activate bash)"
  else
    _path_prepend "${MISE_DATA_DIR:-$HOME/.local/share/mise}/shims"
  fi
fi

unset -f _path_prepend
export PATH
