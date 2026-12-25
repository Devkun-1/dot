# Created by newuser for 5.9.2

export PATH="$HOME/.local/bin:$PATH"
export PATH="/home/kun/.bun/bin:$PATH"

bindkey -v

PROMPT='> %~ '

alias lg=lazygit

alias vi=vi
alias vim=vim
alias nvim=nvim
alias pc=opencode

alias ll="ls -la"
alias l="ls -l"

# plugins 
source ~/.config/zsh/zsh-highlight/zsh-syntax-highlighting.zsh
source ~/.config/zsh/zsh-autosuggestions/zsh-autosuggestions.zsh

## ZSH_HIGHLIGHT
for k in ${(k)ZSH_HIGHLIGHT_STYLES}; do ZSH_HIGHLIGHT_STYLES[$k]='none'; done
ZSH_HIGHLIGHT_STYLES[command]='underline'
ZSH_HIGHLIGHT_STYLES[alias]='underline'
ZSH_HIGHLIGHT_STYLES[builtin]='underline'
ZSH_HIGHLIGHT_STYLES[function]='underline'
ZSH_HIGHLIGHT_STYLES[path]='underline'

## ZSH_AUTOUGGESTIONS
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="underline"








