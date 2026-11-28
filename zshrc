# user-local binaries (installed by install.sh)
export PATH="$HOME/.local/bin:$PATH"
[[ -d ~/.zsh/cache ]] || mkdir -p ~/.zsh/cache

autoload -Uz promptinit
promptinit
#prompt adam1

# Load version control information
autoload -Uz add-zsh-hook vcs_info 
precmd() { vcs_info }

# Format the vcs_info_msg_0_ variable
zstyle ':vcs_info:*' check-for-changes true
zstyle ':vcs_info:*' unstagedstr ' *'
zstyle ':vcs_info:*' stagedstr ' +'
zstyle ':vcs_info:git:*' formats       '%F{grey}( %b%u%c)'
zstyle ':vcs_info:git:*' actionformats '(%b|%a%u%c)'

# Explaining prompt:
#
# %B / %F{n}: begin bold / color
# %b / %f: end bold / color
# %n~: display n latest directories of current directory
# %#: display a '%' (or '#' when root)
# %(..): conditional expression (see docs)
# %?: exit code of last process
# %n@%m: user@host
#PROMPT='%B%F{12}%2~%f %# %b'
#RPROMPT='%(?..%F{red}(%?%) %f)%?' # RPROMPT with last process exit code, if bad

setopt prompt_subst

PROMPT='
%F{cyan}%f %B%F{blue}%50<...<%~%<<%b%f ${vcs_info_msg_0_}
%(?.%F{green}❯.%F{red}❯)%f '

########################


setopt histignorealldups sharehistory

# Use emacs keybindings even if our EDITOR is set to vi
bindkey -e

# Keep 1000 lines of history within the shell and save it to ~/.zsh_history:
HISTSIZE=1000
SAVEHIST=1000
HISTFILE=~/.zsh_history

# Use modern completion system
autoload -Uz compinit

#Autocompletion
#zstyle ':completion:*' menu yes select
zstyle ':completion::complete:*' use-cache 1        #enables completion caching
zstyle ':completion::complete:*' cache-path ~/.zsh/cache
setopt automenu
setopt nomenucomplete
autoload -Uz compinit && compinit -i

# case insensitive path expansion via tab
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# Autosuggestions (fish-like)
[[ -f ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh
# Autosuggestion bindings
bindkey '^[[Z' autosuggest-execute  # shift + tab


#to know the key binding for a key, run `od -c` and press the key
bindkey '^[[3~' delete-char           #enables DEL key proper behaviour
bindkey '^[[1;5C' forward-word        #[Ctrl-RightArrow] - move forward one word
bindkey '^[[1;5D' backward-word       #[Ctrl-LeftArrow] - move backward one word
bindkey  "^A"   beginning-of-line   #[Home] - goes at the begining of the line
bindkey  "^E"   end-of-line         #[End] - goes at the end of the line

#Enables history saving
HISTFILE=~/.histfile
HISTSIZE=1000
SAVEHIST=$HISTSIZE
setopt appendhistory
setopt share_history        #share history between multiple instances of zsh

# fzf
command -v fzf >/dev/null && source <(fzf --zsh)

# git checkout with fzf
gch() {
git checkout $(git branch | fzf --height=40%)
}

# git checkout with fzf
gcha() {
git checkout $(git branch -a | fzf --height=40%)
}

# Also need fish like completion and fzf reverse search
