# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

### Added by Zinit's installe
if [[ ! -f $HOME/.local/share/zinit/zinit.git/zinit.zsh ]]; then
    print -P "%F{33} %F{220}Installing %F{33}ZDHARMA-CONTINUUM%F{220} Initiative Plugin Manager (%F{33}zdharma-continuum/zinit%F{220})ÔÇª%f"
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

#functions is required by termsupport.zsh
zinit depth"1" light-mode for \
  zsh-users/zsh-history-substring-search \
  zsh-users/zsh-autosuggestions \
  wfxr/forgit \
  OMZL::clipboard.zsh \
  OMZL::functions.zsh \
  OMZL::termsupport.zsh \
  OMZP::copyfile \
  OMZP::nvm \
  romkatv/powerlevel10k

# Zsh patina
zinit ice as"program" from"gh-r" pick"zsh-patina-*/zsh-patina" atload'eval "$(zsh-patina activate)" && eval "$(zsh-patina completion)"'
zinit light michel-kraemer/zsh-patina

### End of Zinit's installer chunk

# Evals
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
eval "$(zoxide init zsh)"
eval "$(atuin init zsh --disable-up-arrow)"

# Autocd
setopt autocd

# More Options
setopt extended_glob #extendedglob is a zsh shell option that enables enhanced filename/glob pattern matching beyond the standard wildcard syntax (*(zero or more ocurrences), !(anythinhg except the pattern),etc)
setopt menucomplete # enable menu completion with cycling through matches
# ensure the kbd sequence for Shift+Tab is recognized (common sequences)
bindkey '\e[Z' reverse-menu-complete

# Completions 
# insensitive completion
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*' 
zstyle ':completion:*' menu select
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}

# add completion directory to fpath for the user
fpath=(~/.config/shell_completions $fpath)

# Load zsh completions
autoload -Uz compinit && compinit -u #enables autocompletion

zstyle ':completion:*' special-dirs false
_comp_options+=(globdots) # With hidden files

# History setup
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000

setopt HIST_IGNORE_SPACE # Don't save when prefixed with space
setopt HIST_IGNORE_DUPS  # Don't save duplicate lines
setopt SHARE_HISTORY      # Share history between sessions

# Bindings
# O zsh entra em modo vi quando EDITOR/VISUAL contém "vi" (ex.: nvim). Por isso
# selecionamos o keymap emacs explicitamente. ATENÇÃO: `bindkey -e` reseta a
# main keymap para os padrões do emacs, então ele precisa vir ANTES dos
# bindkeys personalizados — se ficar no fim do arquivo, apaga todos eles
# (Ctrl+Left/Right, Ctrl+Backspace, Home/End, Delete, ^X^E, ^O, ^G...).
bindkey -e

bindkey '^[[1;5D' backward-word     # Ctrl+Left
bindkey '^[[1;5C' forward-word      # Ctrl+Right

bindkey '^H' backward-kill-word     # Ctrl+Backspace
WORDCHARS=${WORDCHARS//\/[&.;]} # Don't consider certain characters (/ & . ;) part of the word

bindkey  "^[[H"   beginning-of-line #Home 
bindkey  "^[[F"   end-of-line       #End
bindkey  "^[[3~"  delete-char       #Delete

FZF_CTRL_R_COMMAND= FZF_ALT_C_COMMAND= source <(fzf --zsh)


#Functions
# Shell wrapper for Yazi
# We suggest using this y shell wrapper that provides the ability to change the current working directory when exiting Yazi.
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
	rm -f -- "$tmp"
}


# zsh-history-substring-search configuration
bindkey "$terminfo[kcuu1]" history-substring-search-up
bindkey "$terminfo[kcud1]" history-substring-search-down
HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=1

# Press 'Ctrl-x Ctrl-e' to launch Vim with current line
autoload edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# run wsl-downlods script
run_windows_downloads() {
    command windows-downloads
    zle reset-prompt
}
zle -N run_windows_downloads
bindkey '^O' run_windows_downloads

# run lazygit
lazygit-widget() {
    lazygit
    zle reset-prompt
}
zle -N lazygit-widget
bindkey '^G' lazygit-widget

#Aliases
#Common aliases
alias nv="nvim"
alias nvd="nvim ."
alias nvf="nvim +GoToFile"
alias nvg="nvim +GoToString"
alias oil="nvim ."
alias tmp='cd /tmp'
alias c="clear"
alias py="python"
alias bat="bat --theme ansi"
if (( $+functions[z] )); then
    alias cd="z"
fi
alias zshr="exec zsh"
alias myip="curl http://ipecho.net/plain; echo"
alias usage='du -h -d1'
command -v trash-put &> /dev/null && alias rm='trash-put'
alias lastmod='find . -type f -not -path "*/\.*" -exec ls -lt {} +'
alias t='exit'
alias cpf='copyfile'

# Aliases de sufixo (suffix aliases): abrem o arquivo no nvim ao digitar o
# nome com a extensão, ex.: `README.md`, `main.py`, `app.ts`, `config.json`.
# Listar os ativos: `alias -s` | Remover: `unalias -s <ext>` (ex.: `unalias -s sh`)
# Obs.: `./script.sh` continua executando o script; `script.sh` abre no nvim.
# Grupos: texto/docs, web/estilos/templates, config/dados, Python,
# TypeScript/JavaScript, Go, Lua/Vim, shells e outras linguagens.
for _nvim_ext in \
  txt md markdown mdx rst org tex bib log bak \
  css scss sass less styl \
  html htm xhtml xml svg \
  vue svelte astro ejs hbs pug twig jinja j2 tmpl gotmpl \
  json jsonc json5 yaml yml toml ini conf cfg env csv tsv sql \
  editorconfig gitignore gitattributes gitconfig dockerignore vimrc zshrc \
  py pyi pyw \
  ts tsx js jsx mjs cjs \
  go mod work \
  lua vim \
  sh bash zsh fish \
  rb php pl pm c h cc cpp cxx hpp hh rs java kt kts scala swift cs fs \
  ex exs erl hrl hs ml mli clj cljs cljc edn r jl dart zig nim asm s \
  tf tfvars hcl \
; do
  alias -s "$_nvim_ext=nvim"
done
unset _nvim_ext

#git
alias g="git"
alias gc="git clone --recurse-submodules"
alias gaa="git add ."
alias gau="git add -u"
alias gp="git push origin HEAD"
alias gpl="git pull"
alias gs="git status"
alias ghopen='open $(git remote get-url origin | sed -E "s#(git@github.com:|https://github.com/)#https://github.com/#; s/\.git$//")'

#docker 
alias stopallcontainers='docker ps -q | xargs docker stop'
#remove unused containers, but keep the volumes
alias pruneallcontainers='docker system prune -a'
#compose aliases
alias dcup='docker compose up'
alias dcdown='docker compose down'
alias dcstop='docker compose stop'
alias lad=lazydocke
alias lag=lazygit


# Detect available package manage
if command -v apt &> /dev/null; then
  alias pacin="sudo apt install -y"
  alias pacud="sudo apt update"
  alias pacug="sudo apt upgrade -y"
  alias pacse="apt search"
  alias pacre="sudo apt purge"
  alias pacfo="apt show"
  alias pacch="apt -qq list"
elif command -v yay &> /dev/null; then
  alias pacin="sudo pacman -S --needed"
  alias pacud="sudo pacman -Syu"
  alias pacse="pacman -Ss"
  alias pacre="sudo pacman -Rns"
  alias pacfo="pacman -Si"
  alias pacch="pacman -Qi"
  alias pacun="sudo rm /var/lib/pacman/db.lck"
  alias paccl='sudo pacman -Rs -- $(pacman -Qtdq)'
  alias aurup='yay -Sua'
  alias aurin='yay -S'
  alias aurse='yay -Ss'
  alias aurre='yay -Rns'
  alias aurli="pacman -Qm"
fi

#Exports
export EDITOR=nvim
export SUDO_EDITOR=nvim
export HOMEBREW_NO_AUTO_UPDATE=1
export MANPAGER='nvim +Man!'

#from ThePrimeagen: add a folder to PATH
addToPath() {
    if [[ "$PATH" != *"$1"* ]]; then
        export PATH=$PATH:$1
    fi
}

addToPathFront() {
    if [[ "$PATH" != *"$1"* ]]; then
        export PATH=$1:$PATH
    fi
}

addToPath "$HOME/.local/bin"
addToPath "$HOME/.local/utilities"

alias gcm='noglob gcm_real'
gcm_real() {
  git commit -m "$*"
}

#eza aliases
if command -v eza &> /dev/null; then
  alias ls='eza --icons --classify=auto'
  alias l='eza -l --icons --classify=auto'
  alias la='eza -la --icons --classify=auto'
  alias lla='eza -a --icons --classify=auto'
  alias lt='eza --tree --icons --classify=auto'
fi

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

