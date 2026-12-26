hyfetch

HISTFILE=~/.histfile
HISTSIZE=1000
SAVEHIST=1000
bindkey -e
zstyle :compinstall filename '/home/elkip/.zshrc'
autoload -Uz colors && colors
autoload -Uz vcs_info
autoload -Uz compinit
compinit


setopt PROMPT_SUBST
PROMPT='
%F{39}╭─%f %F{51}󰣇 %n%f %F{240}@%f %F{213}%m%f %F{45}%~%f ${vcs_info_msg_0_:+%F{220}${vcs_info_msg_0_}%f %(?.%F{46}✔.%F{196}✘)%f
%F{39}╰─❯%f '

RPROMPT='%F{244}%D{%H:%M:%S}%f'
# End of lines added by compinstall

export EDITOR=vim
export CHROME_BIN=/usr/bin/chromium
export TERM=xterm-256color
# Aliases
alias vi='vim'
alias ls='eza --icons -lah'
alias confh='$EDITOR ~/.config/hypr/hyprland.lua'
alias confw='$EDITOR ~/.config/waybar/config.jsonc'
alias confz='$EDITOR ~/.zshrc'
alias confk='$EDITOR ~/.config/kitty/kitty.conf'
alias dots='cd ~/Workspace/dotfiles'
alias pydev='source ~/Packages/Python/pydev/bin/activate'

source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Lazy-load nvm for faster shell startup
_lazy_nvm() {
  unset -f nvm node npm npx ng
  source /usr/share/nvm/init-nvm.sh
  # Load Angular CLI autocompletion after nvm
  command -v ng &>/dev/null && source <(ng completion script)
}
nvm() { _lazy_nvm; nvm "$@"; }
node() { _lazy_nvm; node "$@"; }
npm() { _lazy_nvm; npm "$@"; }
npx() { _lazy_nvm; npx "$@"; }
ng() { _lazy_nvm; ng "$@"; }
