#
#     _ __ | |__ _______| |__
#    | '_ \| '_ \_  / __| '_ \
#   | |_) | |_) / /\__ \ | | |
#  | .__/|_.__/___|___/_| |_|
# |_|
#
# Start profiling shell init
[[ ! -z "$PROFILE_ZSH" ]] && zmodload zsh/zprof

# Resolve the dotfiles repo root from this file, including through the stow symlink
_dotfiles_source="${(%):-%x}"
while [[ -L "$_dotfiles_source" ]]; do
  _dotfiles_link="$(readlink "$_dotfiles_source")"
  [[ "$_dotfiles_link" != /* ]] && _dotfiles_link="$(dirname "$_dotfiles_source")/$_dotfiles_link"
  _dotfiles_source="$_dotfiles_link"
done
DOTFILES="$(cd "$(dirname "$_dotfiles_source")/.." && pwd)"
export DOTFILES
unset _dotfiles_source _dotfiles_link

# Need this for some os-specific settings
source "$DOTFILES/scripts/lib.sh"
OS=$(detect_os)

# Searchable sections:
#
#   config.env
#   config.directories
#   config.zinit
#     config.zinit.plugins
#     config.zinit.snippets
#     config.zinit.config
#   config.path
#   config.history
#   config.sourcing
#   config.functions
#   config.mise / config.tools
#   config.fnm
#   config.pnpm
#   config.bun
#   config.neovim
#   config.golang
#   config.haskell
#   config.zoxide
#   config.fzf
#   config.aliases
#   config.prompt

# =============================================================================
# ENVIRONMENT
# config.env
# =============================================================================

export VISUAL="nvim"
export EDITOR="nvim"
# Do NOT export TERM here. This runs before tmux starts, so tmux would read the client
# TERM as tmux-256color instead of the real terminal (xterm-ghostty), losing capabilities
# it cannot then detect - notably OSC 8 hyperlinks, which breaks cmd+click on links.
# tmux sets TERM=tmux-256color inside panes itself via `default-terminal`.

export GITHUBUSER="pbzona"

# Using mostly defaults for predictability
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_DATA_DIRS="/usr/local/share:/usr/share"
export XDG_CONFIG_DIRS="/etc/xdg"
export XDG_CACHE_HOME="$HOME/.cache"

export KUBECONFIG=~/.kube/k3s.yaml

# =============================================================================
# DIRECTORIES
# config.directories
# =============================================================================

export PROJECTS="$HOME/Projects"


# =============================================================================
# ZINIT
# config.zinit
# =============================================================================

if [[ -f "/opt/homebrew/bin/brew" ]] then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Set the directory we want to store zinit and plugins
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname $ZINIT_HOME)"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

source "${ZINIT_HOME}/zinit.zsh"

# ZINIT PLUGINS
# ----------------------------------------------------------------------------
# config.zinit.plugins
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
zinit light zsh-users/zsh-syntax-highlighting
zinit light Aloxaf/fzf-tab

# More feature complete than set -o vi
zinit ice depth=1
zinit light jeffreytse/zsh-vi-mode

export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=242"
export ZSH_AUTOSUGGEST_STRATEGY=(history completion)
export ZVM_VI_ESCAPE_BINDKEY=jj

# ZINIT SNIPPETS
# ----------------------------------------------------------------------------
# config.zinit.snippets
zinit snippet OMZP::git
zinit snippet OMZP::sudo

# ZINIT CONFIG
# ----------------------------------------------------------------------------
# config.zinit.config
autoload -Uz compinit && compinit

zinit cdreplay -q

# =============================================================================
# PATH CONFIG
# config.path
# =============================================================================

setopt extended_glob null_glob

path=(
  $HOME/.local/bin
  $HOME/bin
  $HOME/.local/share
  $DOTFILES/bin
  $DOTFILES/scripts
  $path
)

# Weird homebrew shit - I don't want the full server installed, but there's a conflict
# with the binary or something.
if [[ "$OS" == "macos" ]]; then
  export PATH="/usr/local/opt/mysql-client/bin:$PATH"
fi

# Remove duplicate entries
typeset -U path

# Do this at the end so I don't forget and confuse myself
export PATH

# =============================================================================
# HISTORY
# config.history
# =============================================================================

HISTSIZE=5000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase

setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

# =============================================================================
# COMPLETIONS
# config.completions
# =============================================================================

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'

# =============================================================================
# SOURCING
# config.sourcing
# =============================================================================

SECRETS_FILE="$HOME/.privaterc"
if [[ -f "$SECRETS_FILE" ]]; then
  source "$SECRETS_FILE"
fi

# =============================================================================
# FUNCTIONS
# config.functions
# =============================================================================

function killport() { lsof -i TCP:$1 | grep LISTEN | awk '{print $2}' | xargs kill -9 }

# =============================================================================
# MISE / DEV TOOLS
# config.mise config.tools
# =============================================================================

if [[ -f "$HOME/.local/bin/mise" ]]; then
  eval "$(~/.local/bin/mise activate zsh)"
fi

# =============================================================================
# FNM
# config.fnm
# =============================================================================

# Need this in order for VS Code to properly switch binary versions, otherwise would use mise
if [[ "$OS" == "macos" ]]; then
  FNM_PATH="/opt/homebrew/opt/fnm/bin"
  if [ -d "$FNM_PATH" ]; then
    eval "`fnm env`"
  fi
fi


# =============================================================================
# NEOVIM
# config.neovim
# =============================================================================
#
# Allow easy switching between different configs
# See: https://gist.github.com/elijahmanor/b279553c0132bfad7eae23e34ceb593b

alias nvim-chad="NVIM_APPNAME=NvChad nvim"
alias nvim-astro="NVIM_APPNAME=AstroNvim nvim"
alias nvim-kick="NVIM_APPNAME=KickstartNvim nvim"
alias nvim-lazy="NVIM_APPNAME=LazyVim nvim"

function nvims() {
  opts=("default" "NvChad" "AstroNvim" "KickstartNvim" "LazyVim")
  config=$(printf "%s\n" "${opts[@]}" | fzf --prompt=" Neovim Config  " --height=~50% --layout=reverse --border --exit-0)
  if [[ -z $config ]]; then
    echo "Nothing selected"
    return 0
  elif [[ $config == "default" ]]; then
    config=""
  fi
  NVIM_APPNAME=$config nvim $@
}

# =============================================================================
# PNPM
# config.pnpm
# =============================================================================
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# =============================================================================
# Bun
# config.bun
# =============================================================================
if [ -d "$HOME/.cache/.bun/bin" ]; then
  export PATH="$HOME/.cache/.bun/bin:$PATH"
fi

# =============================================================================
# TMUX
# config.tmux
# =============================================================================

# ...

# =============================================================================
# GOLANG
# config.golang
# =============================================================================

# export GOROOT=$HOME/.go
# export GOPATH=$HOME/go
# export PATH=$PATH:$GOROOT/bin:$GOPATH/bin


# =============================================================================
# HASKELL
# config.haskell
# =============================================================================
[ -f "$HOME/.ghcup/env" ] && . "$HOME/.ghcup/env" # ghcup-env

# =============================================================================
# ZOXIDE
# config.zoxide
# =============================================================================

if command -v zoxide &> /dev/null; then
  eval "$(zoxide init zsh)"
fi

# =============================================================================
# FZF
# config.fzf
# =============================================================================

if [ -f ~/.fzf.zsh ]; then
  source ~/.fzf.zsh
elif command -v fzf &> /dev/null; then
  source <(fzf --zsh)
fi

export FZF_DEFAULT_OPTS="--layout=reverse"

# =============================================================================
# ALIASES
# config.aliases
# =============================================================================

# platform specific
if [[ "$OS" == "linux" ]]; then
  source "$DOTFILES/aliases/linux.zsh"
fi

if [[ "$OS" == "macos" ]]; then
  source "$DOTFILES/aliases/macos.zsh"
fi

# Keep aliases separate for organization
source "$DOTFILES/aliases/common.zsh"

# One-liners
# ==========

# find man pages interactively (broken without omz)
alias fman="compgen -c | fzf | xargs man"

# find pid interactively
alias fpid="ps aux | fzf | awk '{print $2}'"

# finds all files recursively and sorts by last modification, ignore hidden files
alias lastmod='find . -type f -not -path "*/\.*" -exec ls -lrt {} +'

# generate a random secret
alias secret="openssl rand -hex 32"

# =============================================================================
# PROMPT
# config.prompt
# =============================================================================

zinit ice compile'(pure|async).zsh' pick'async.zsh' src'pure.zsh'
zinit light sindresorhus/pure

# bun completions
[ -s "/opt/homebrew/share/zsh/site-functions/_bun" ] && source "/opt/homebrew/share/zsh/site-functions/_bun"

# pzona.biz CLI
export PATH="/Users/phil/Projects/pzona.biz/bin:$PATH"

# Finish profiling
[[ ! -z "$PROFILE_ZSH" ]] && zprof
