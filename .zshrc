#!/usr/bin/env zsh

# Keep initialization that requires console input above this block.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

ZINIT_HOME="${HOME}/.zinit/zinit.git"
[ ! -d $ZINIT_HOME ] && mkdir -p "$(dirname $ZINIT_HOME)"
[ ! -d $ZINIT_HOME/.git ] && git clone --depth 1 --single-branch 'https://github.com/zdharma-continuum/zinit.git' "$ZINIT_HOME"
source "${ZINIT_HOME}/zinit.zsh"

export _ZO_DOCTOR=0

# PATHs
typeset -U path PATH
path=(
  $HOME/.local/bin(N/)
  $HOME/.cargo/bin(N/)
  $HOME/go/bin(N/)
  $HOME/google-cloud-sdk/bin(N/)
  ${KREW_ROOT:-$HOME/.krew}/bin(N/)
  ${HOMEBREW_PREFIX:=/opt/homebrew}/opt/grep/libexec/gnubin(N/)
  ${HOMEBREW_PREFIX:=/opt/homebrew}/opt/curl/bin(N/)
  $path
)

zinit depth"1" lucid light-mode for \
  id-as'iTerm2-shell-integration' \
    atload'PATH+=:$(pwd)/utilities'\
    pick"shell_integration/zsh" \
    if'[[ "$LC_TERMINAL" == "iTerm2" ]]' \
    @gnachman/iTerm2-shell-integration

# zinit lucid light-mode from'gh-r' as'command' bpick'starship-*.tar.gz' pick'starship' nocd for \
#   atload'eval "$(starship init zsh)"' \
#   @starship/starship

for prompt_config in "$HOME/.zsh/powerlevel10k-generated.zsh" "$HOME/.zsh/powerlevel10k-settings.zsh"; do
  zinit ice link light-mode
  if [[ -r "$prompt_config" ]]; then
    zinit snippet "$prompt_config"
  else
    zinit snippet "https://raw.githubusercontent.com/Sad-Soul-Eater/dotfiles/master/.zsh/${prompt_config:t}"
  fi
done
# Keep startup output (e.g. mise errors) without an extra Powerlevel10k warning.
typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet

# Match Powerlevel10k's prebuilt daemon pin in gitstatus/install.info.
zinit lucid light-mode from'gh-r' ver'v1.5.4' bpick'gitstatusd-*.tar.gz' as'null' for \
  id-as'gitstatusd' \
    @romkatv/gitstatus
export GITSTATUS_CACHE_DIR="${ZINIT[PLUGINS_DIR]}/gitstatusd"
export GITSTATUS_AUTO_INSTALL=0

zinit depth'1' nocd light-mode for \
  id-as'powerlevel10k' \
    @romkatv/powerlevel10k

# Secrets
if [[ -r "$HOME/.zsh/secrets.zsh" ]]; then
  zinit ice link light-mode
  zinit snippet "$HOME/.zsh/secrets.zsh"
fi

# Oh My Zsh libs
# https://github.com/ohmyzsh/ohmyzsh/tree/master/lib
zinit light-mode for \
  OMZL::completion.zsh \
  OMZL::directories.zsh \
  OMZL::git.zsh \
  OMZL::history.zsh \
  OMZL::key-bindings.zsh

# Use the plugin's native fpath before mise registers its tool-specific loaders.
zinit depth'1' lucid light-mode for \
  id-as'zsh-completions' \
    nocompletions \
    atload'zicompinit; zicdreplay' \
    @zsh-users/zsh-completions

_mise_activate() {
  # Load global tools first. Returning to the project runs mise's chpwd hook.
  setopt localoptions pushdsilent nopushdignoredups
  local start=$PWD OLDPWD=$OLDPWD
  [[ $start == $HOME ]] || builtin pushd -q -- "$HOME" || return 1
  {
    local cli_config="${XDG_CONFIG_HOME:-$HOME/.config}/mise/conf.d/cli.toml"
    local stamp="${XDG_CACHE_HOME:-$HOME/.cache}/mise/dotfiles-installed"
    if [[ -f $cli_config && ( ! -e $stamp || $cli_config -nt $stamp || $cli_config -ot $stamp ) ]]; then
      # Capture the manifest's mtime before installation so concurrent edits trigger another run.
      local pending=$stamp.$$
      mkdir -p "${stamp:h}" && touch -r "$cli_config" "$pending" &&
        mise install && mv -f "$pending" "$stamp" || rm -f "$pending"
    fi
    eval "$(mise activate zsh)"
  } always {
    [[ $start == $HOME ]] || builtin popd
  }
}

zinit lucid light-mode nocd as'null' for \
  id-as'mise-activate' \
    has'mise' \
    atload'_mise_activate' \
    @zdharma-continuum/null

# Google Cloud SDK completion
_ZSHRC_GCLOUD_COMPLETION_FILE="${HOME}/google-cloud-sdk/completion.zsh.inc"
if [[ -r "$_ZSHRC_GCLOUD_COMPLETION_FILE" ]]; then
  zinit ice id-as"google-cloud-sdk-completion" wait'0a' lucid link light-mode
  zinit snippet "$_ZSHRC_GCLOUD_COMPLETION_FILE"
fi

# Cache by resolved executable so mise upgrades and downgrades select matching scripts.
_ZSHRC_FILE=${${(%):-%x}:a}
_zsh_cache() {
  local script=$1 cmd=$2
  shift 2
  (( $+commands[$cmd] )) || return 1
  local exe=${commands[$cmd]:A}
  local dir=${XDG_CACHE_HOME:-$HOME/.cache}/zsh$exe
  local file=$dir/$script
  if [[ ! -s $file || $exe -nt $file || $_ZSHRC_FILE -nt $file ]]; then
    mkdir -p "$dir" || return
    local tmp=$file.$$
    (builtin cd -q -- "$HOME" && command "$@") >| "$tmp" && [[ -s $tmp ]] && mv -f "$tmp" "$file" || {
      rm -f "$tmp"
      return 1
    }
    zcompile "$file"
  fi
  REPLY=$file
}

_zsh_init() {
  local REPLY
  # Split the generator into arguments without evaluating it as shell code.
  _zsh_cache init.zsh "$1" "${(@Q)${(z)2}}" && source "$REPLY"
}

# Register a program and its generator command without running it until first Tab.
_zsh_complete() {
  compdef -pe "_zsh_load_completion ${3:--z} $2" "$1"
}

# Zsh sets $service to the completion target, which can differ from the generator.
_zsh_load_completion() {
  local REPLY cmd=$service fn=_$service mode=$1
  shift
  _zsh_cache "$fn" "$cmd" "$@" || return 1
  (( $+functions[$fn] )) && unfunction "$fn"
  autoload -U "$mode" "$REPLY"
  _compskip=all
  "$fn"
  local ret=$?
  # Keep a private copy because mise can replace the original on cd.
  functions -c "$fn" "_dotfiles$fn"
  compdef -pe "_compskip=all; _dotfiles$fn" "$cmd"
  return $ret
}

_init_programs() {
  # Load fzf first so Atuin owns Ctrl-R.
  _zsh_init fzf 'fzf --zsh'
  _zsh_init atuin 'atuin init zsh'
  _zsh_init direnv 'direnv hook zsh'
  _zsh_init zoxide 'zoxide init zsh --cmd cd'

  _zsh_init sofka 'sofka completion zsh'

  # These completions stay loaded until the next shell, even across project changes.
  _zsh_complete mise 'mise completion zsh'

  _zsh_complete atuin 'atuin gen-completions --shell zsh'
  _zsh_complete f2 'mise completion zsh --tool f2'
  _zsh_complete bat 'bat --completion zsh'
  _zsh_complete fd 'fd --gen-completions zsh'
  _zsh_complete lsd 'mise completion zsh --tool lsd'
  _zsh_complete rg 'rg --generate complete-zsh'
  _zsh_complete sd 'mise completion zsh --tool sd'

  _zsh_complete delta 'delta --generate-completion zsh'
  _zsh_complete gh 'gh completion -s zsh'
  # LazyGit registers its function without invoking it. Use ksh-style autoload.
  _zsh_complete lazygit 'lazygit completion zsh' -k

  _zsh_complete cilium 'cilium completion zsh'
  _zsh_complete k9s 'k9s completion zsh'
  _zsh_complete kubectl 'kubectl completion zsh'
  # Use kubectl's cached script; it asks $words[1] for candidates.
  compdef '_dispatch kubectl kubectl' kubecolor
  _zsh_complete talosctl 'talosctl completion zsh'
  _zsh_complete helm 'helm completion zsh'

  _zsh_complete tofu 'tofu completion zsh'
  _zsh_complete topgrade 'topgrade --gen-completion zsh'

  unfunction _mise_activate _zsh_init _zsh_complete _init_programs
}

zinit wait'0a' lucid light-mode as'null' for \
  id-as'system-inits' \
    atinit'_init_programs' \
    @zdharma-continuum/null

# Oh My Zsh plugins
# https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins
zinit wait'0b' lucid light-mode for \
  OMZP::git \
  OMZP::sudo \
  OMZP::systemd

zinit depth'1' wait'0b' lucid light-mode for \
  id-as'fzf-tab' \
    has'fzf' \
    @Aloxaf/fzf-tab

zinit depth'1' wait'0c' lucid light-mode for \
  id-as'fast-syntax-highlighting' \
    @zdharma-continuum/fast-syntax-highlighting \
  id-as'zsh-autosuggestions' \
    atload'_zsh_autosuggest_start' \
    @zsh-users/zsh-autosuggestions

if (( $+commands[nvim] )); then
  export EDITOR="nvim"
  export VISUAL="$EDITOR"
  alias v="$EDITOR"
fi

if (( $+commands[htop] )); then
  alias h=htop
fi

if (( $+commands[kubectl] )); then
  if (( $+commands[kubecolor] )); then
    alias kubectl=kubecolor
  fi
  alias k=kubectl
fi

if (( $+commands[lsd] )); then
  alias ls="lsd --size=short"
  alias lt="ls --tree"
fi

if (( $+commands[bat] )); then
  alias cat="bat --decorations never --paging never"
fi

if (( $+commands[fd] )); then
  export FZF_DEFAULT_COMMAND="fd --type f --hidden --exclude .git"
  export FZF_ALT_C_COMMAND="fd --type=d --hidden --exclude .git"
fi

# Disable highlighting of text pasted into the command line
zle_highlight=('paste:none')

# https://wiki.archlinux.org/index.php/zsh#Persistent_rehash
zstyle ':completion:*' rehash true

setopt interactive_comments

# Update Zinit plugins and restart Zsh
zup() {
  zinit update --all "$@"
  exec zsh
}