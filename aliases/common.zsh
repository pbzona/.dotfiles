# Short
alias cl=clear
alias d=docker
alias k=kubectl
alias l="eza -1"
alias t=tmux
alias v=nvim

# Overrides
alias vim=nvim
alias cd=z

# zsh
alias config="$EDITOR $HOME/.zshrc"
alias reload="source $HOME/.zshrc"

# tmux
alias ta="tmux attach"
alias td="tmux detach"
alias trs="tmux rename-session"
alias trw="$DOTFILES/scripts/tmux-rename-window.sh"
alias ts="tmux-sessionizer" # Custom script in ~/.local/bin
alias tx="tmuxinator"

# ls
alias ls="eza"
alias la="eza -lag --all --icons --git --color=always"

# cd
alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."
alias back="cd -"
alias proj="cd $PROJECTS"
alias dotfiles="cd $DOTFILES"

# fnm
alias nvm="fnm"

# pnpm
alias pnpx="pnpm dlx"

# docker/k8s
alias kctx="kubectl set-context"
alias kgp="kubectl get pods"

# git
alias gs="git status"
alias gc="git commit -m" # Must provide your own message
alias gp="git push"
alias gl="git log --oneline"
alias nope="git log --oneline | head -n 1 | cut -d' ' -f1 | xargs git revert"

# miscellaneous
alias chx="chmod +x"
