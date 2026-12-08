# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# _shell_name="${ZSH_VERSION:+zsh}"
# _shell_name="${_shell_name:-bash}"

# eval "$(starship init "$_shell_name")"

### Added by Zinit's installer
if [[ ! -f $HOME/.local/share/zinit/zinit.git/zinit.zsh ]]; then
    print -P "%F{33} %F{220}Installing %F{33}ZDHARMA-CONTINUUM%F{220} Initiative Plugin Manager (%F{33}zdharma-continuum/zinit%F{220})…%f"
    command mkdir -p "$HOME/.local/share/zinit" && command chmod g-rwX "$HOME/.local/share/zinit"
    command git clone https://github.com/zdharma-continuum/zinit "$HOME/.local/share/zinit/zinit.git" && \
        print -P "%F{33} %F{34}Installation successful.%f%b" || \
        print -P "%F{160} The clone has failed.%f%b"
fi

source "$HOME/.local/share/zinit/zinit.git/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

# Load a few important annexes, without Turbo
# (this is currently required for annexes)
zinit light-mode for \
    zdharma-continuum/zinit-annex-as-monitor \
    zdharma-continuum/zinit-annex-bin-gem-node \
    zdharma-continuum/zinit-annex-patch-dl \
    zdharma-continuum/zinit-annex-rust

### End of Zinit's installer chunk

# Load OMZ libs we need
zinit snippet OMZL::git.zsh
zinit snippet OMZL::directories.zsh
zinit snippet OMZL::theme-and-appearance.zsh
zinit snippet OMZL::async_prompt.zsh

# eza config - must be set BEFORE loading the plugin
zstyle ':omz:plugins:eza' 'dirs-first' yes
zstyle ':omz:plugins:eza' 'git-status' yes
zstyle ':omz:plugins:eza' 'header' yes
zstyle ':omz:plugins:eza' 'icons' yes

# Load OMZ plugins
zinit snippet OMZP::git
# zinit snippet OMZP::brew
zinit snippet OMZP::direnv
zinit snippet OMZP::eza
zinit snippet OMZP::sudo
zinit snippet OMZP::archlinux
zinit snippet OMZP::extract
zinit snippet OMZP::aws
zinit snippet OMZP::kubectl
zinit snippet OMZP::kubectx
zinit snippet OMZP::command-not-found
zinit snippet OMZP::aws
zinit snippet OMZP::python
zinit snippet OMZP::docker
zinit snippet OMZP::docker-compose

# Load completions
autoload -Uz compinit && compinit
zinit cdreplay -q

### PL10k
zinit ice depth=1; zinit light romkatv/powerlevel10k

# zsh plugins
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
zinit light Aloxaf/fzf-tab

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Keybindings
bindkey -e
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward
# Bind Up Arrow/Down
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

bindkey '^[w' kill-region

# Edit Command Buffer
# -------------------------------------------
# Open the current command in your $EDITOR (e.g., neovim)
# Press Ctrl+X followed by Ctrl+E to trigger
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey "^X^E" edit-command-line

# Magic Space - Expand History
# -------------------------------------------
# Expands history expressions like !! or !$ when you press space
bindkey " " magic-space

# History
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

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'

# Shell integrations (skipped where the tool is not installed)
command -v fzf >/dev/null && eval "$(fzf --zsh)"
command -v zoxide >/dev/null && eval "$(zoxide init --cmd cd zsh)"

# Aliases
alias please="sudo"
alias gdiff="git diff --no-index"

# Global Aliases - Use Anywhere in Commands
# -------------------------------------------
# Redirect stderr to /dev/null
alias -g NE='2>/dev/null'
# Redirect stdout to /dev/null
alias -g NO='>/dev/null'
# Redirect both stdout and stderr to /dev/null
alias -g NUL='>/dev/null 2>&1'

# Suffix Aliases - Open Files by Extension
# -------------------------------------------
# Just type the filename to open it with the associated program
alias -s json=jless
alias -s md=bat
alias -s go='$EDITOR'
alias -s rs='$EDITOR'
alias -s txt=bat
alias -s log=bat
alias -s py='$EDITOR'
alias -s js='$EDITOR'
alias -s ts='$EDITOR'

# Node version manager: set per machine in ~/.zshrc.local (fnm or mise).

# chpwd Hook - Run Commands on Directory Change
# -------------------------------------------
# NOTE: Only one chpwd hook can be defined at once
# To merge them, use add-zsh-hook which is mentioned below

# To merge hooks, use add-zsh-hook
# Load zsh's hook helper (provides add-zsh-hook)

autoload -Uz add-zsh-hook

# --- auto_ls -------------------------------------------------------------
# ls on cd, but skip huge directories. Uses a zsh glob to count entries,
# which is much cheaper than forking `ls | wc -l`.
function auto_ls() {
  local -a entries
  entries=( *(N) )              # (N) = nullglob: empty array if no matches
  if (( ${#entries} < 50 )); then
    ls
  else
    print -P "%F{yellow}(${#entries} entries — run 'ls' to view)%f"
  fi
}

# --- auto_venv -----------------------------------------------------------
# Auto-activate a project's .venv when you cd into it, and deactivate when
# you leave. Handles hopping straight from one project to another.
function auto_venv() {
  # If a venv is currently active, decide whether to keep it or drop it.
  if [[ -n "$VIRTUAL_ENV" ]]; then
    # ${VIRTUAL_ENV:h} = parent dir of the venv, i.e. the project root.
    local root="${VIRTUAL_ENV:h}"
    # Anchored prefix match: PWD must be the root or a subdir of it.
    # (Plain substring matching would falsely keep "proj" active in "proj-other".)
    [[ "$PWD" == "$root" || "$PWD" == "$root"/* ]] && return
    # We've left the project — drop the venv and fall through to look
    # for a new one (so project A -> project B activates B's venv).
    deactivate 2>/dev/null
  fi

  # Walk up the directory tree looking for a .venv to activate.
  local dir="$PWD"
  while [[ -n "$dir" && "$dir" != "/" ]]; do
    if [[ -f "$dir/.venv/bin/activate" ]]; then
      source "$dir/.venv/bin/activate"
      return
    fi
    dir="${dir:h}"   # ${dir:h} = parent directory (zsh modifier)
  done
}

# Register all three as chpwd hooks (fired by zsh after every successful cd).
add-zsh-hook chpwd auto_ls
add-zsh-hook chpwd auto_venv

# Switch p10k color theme at runtime. Usage: p10k_theme <name>
# Theme files live in ${XDG_CONFIG_HOME:-$HOME/.config}/p10k-themes/<name>.zsh
function p10k_theme() {
  local theme="${1:-default}"
  local theme_dir="${XDG_CONFIG_HOME:-$HOME/.config}/p10k-themes"
  local theme_file="$theme_dir/$theme.zsh"
  if [[ ! -f $theme_file ]]; then
    print -P "%F{160}p10k_theme: '$theme' not found at $theme_file%f" >&2
    return 1
  fi
  export P10K_ACTIVE_THEME="$theme"
  print -n "$theme" > "${XDG_CONFIG_HOME:-$HOME/.config}/p10k-themes/.active"
  source "$theme_file"
  source "${POWERLEVEL9K_CONFIG_FILE:-$HOME/.p10k.zsh}"
}
# Tab completion for p10k_theme
compdef '_arguments "1:theme:($(basename -a ${XDG_CONFIG_HOME:-$HOME/.config}/p10k-themes/*.zsh 2>/dev/null | sed s/\\.zsh$///))"' p10k_theme 2>/dev/null || true

# JAVA
# export JAVA_OPTS="-Djdk.xml.totalEntitySizeLimit=0"

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# Load Angular CLI autocompletion (guarded so a missing ng never breaks shell startup).
command -v ng >/dev/null 2>&1 && source <(ng completion script)

# >>> df-p10k-themes >>>
[ -f "${XDG_CONFIG_HOME:-$HOME/.config}/df-p10k-themes/active.zsh" ] \
  && source "${XDG_CONFIG_HOME:-$HOME/.config}/df-p10k-themes/active.zsh"
# <<< df-p10k-themes <<<


export PATH="$HOME/.local/bin:$PATH"

# Settings for this machine only (not in the dotfiles repo).
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
