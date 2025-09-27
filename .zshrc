# --- Core paths ---------------------------------------------------------------
export ZDOTDIR="${ZDOTDIR:-$HOME}"
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"

# Add common user bins first (deduped)
typeset -U path
path=($HOME/.local/bin $HOME/bin /usr/local/bin $path)
export PATH

# --- XDG + history (faster & cleaner) ----------------------------------------
: "${XDG_CACHE_HOME:=$HOME/.cache}"
: "${XDG_STATE_HOME:=$HOME/.local/state}"
mkdir -p "$XDG_CACHE_HOME/zsh" "$XDG_STATE_HOME/zsh"

HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=1000000
SAVEHIST=$HISTSIZE

# --- UI ----------------------------------------------------------------------
export COLORTERM=truecolor
ZSH_THEME="asenchooo"

# --- fzf (+fd) with smart fallbacks ------------------------------------------
if command -v fd >/dev/null 2>&1; then
  _fd='fd --type f --hidden --follow --exclude .git'
  _fdd='fd --type d --hidden --follow --exclude .git'
else
  _fd='find -L . -type f 2>/dev/null'
  _fdd='find -L . -type d 2>/dev/null'
fi
export FZF_DEFAULT_COMMAND="$_fd"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="$_fdd"

if command -v bat >/dev/null 2>&1; then
  _preview="bat --style=numbers --color=always --line-range :500 {}"
else
  _preview="head -n 200 {}"
fi
export FZF_DEFAULT_OPTS="${FZF_DEFAULT_OPTS:-} --height 40% --layout=reverse --border --bind 'ctrl-/:toggle-preview' --preview '$_preview'"

# --- Shell options ------------------------------------------------------------
setopt AUTO_CD AUTO_PUSHD PUSHD_SILENT
setopt INTERACTIVE_COMMENTS
setopt COMPLETE_IN_WORD
setopt NO_CASE_GLOB
setopt PROMPT_SUBST

# History behavior (fewer dupes, safer edits, live append)
setopt APPEND_HISTORY INC_APPEND_HISTORY EXTENDED_HISTORY HIST_VERIFY
setopt HIST_EXPIRE_DUPS_FIRST HIST_IGNORE_ALL_DUPS HIST_REDUCE_BLANKS HIST_SAVE_NO_DUPS
setopt SHARE_HISTORY

# --- Completion: fast & cached -----------------------------------------------
zmodload zsh/complist
autoload -Uz compinit
ZSH_COMPDUMP="$XDG_CACHE_HOME/zsh/.zcompdump-$ZSH_VERSION"
compinit -d "$ZSH_COMPDUMP"

# Compile the dump once for speed
if [[ -s "$ZSH_COMPDUMP" && ( ! -s "$ZSH_COMPDUMP.zwc" || "$ZSH_COMPDUMP" -nt "$ZSH_COMPDUMP.zwc" ) ]]; then
  zcompile "$ZSH_COMPDUMP" 2>/dev/null
fi

# Completion quality-of-life
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}' 'r:|[._-]=**' 'l:|=* r:|=*'
zstyle ':completion:*' menu select
zstyle ':completion:*' rehash true
zstyle ':completion:*' completer _extensions _complete _approximate

# --- Oh My Zsh ---------------------------------------------------------------
plugins=(
  git
  fzf
  ssh
  suse
  sudo
  vscode
  terraform
  # extras you might like:
  # extract colored-man-pages z
)
source "$ZSH/oh-my-zsh.sh"

# --- Aliases -----------------------------------------------------------------
alias mtr='sudo mtr'

# --- Optional: compile this file (tiny startup boost) -------------------------
if [[ -f "$HOME/.zshrc" && ( ! -f "$HOME/.zshrc.zwc" || "$HOME/.zshrc" -nt "$HOME/.zshrc.zwc" ) ]]; then
  zcompile "$HOME/.zshrc" 2>/dev/null
fi

# --- Local overrides (keep personal stuff here) -------------------------------
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
