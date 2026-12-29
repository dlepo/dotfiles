# Completion (include Homebrew's completions)
[ -n "$HOMEBREW_PREFIX" ] && fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)
autoload -U compinit && compinit

# History
HISTFILE="$ZDOTDIR/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_FCNTL_LOCK HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY

# Catppuccin Mocha-inspired prompt
autoload -Uz colors && colors
PROMPT='%F{110}%n%f@%F{146}%m%f:%F{111}%~%f %# '

# Aliases
alias l='ls -lah'
alias la='eza -a --icons'
alias ll='eza -la --icons'
alias lo='ll --sort=modified'
alias ls='eza -l --icons'
alias lsa='ls -lah'
alias vi=nvim
alias vim=nvim
