# Interactive bash.
[[ $- != *i* ]] && return

[ -f "$HOME/.config/shell/env.sh" ] && . "$HOME/.config/shell/env.sh"

alias ls='ls --color=auto'
alias grep='grep --color=auto'

command -v starship >/dev/null && eval "$(starship init bash)"
command -v fzf >/dev/null && eval "$(fzf --bash)"
