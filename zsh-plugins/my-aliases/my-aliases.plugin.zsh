# Skip in Claude Code's shell: these aliases shadow core commands (ls, cat, cp, mv)
[[ -n $CLAUDECODE || -n $OPENCODE || -n $AGENT ]] && return

# =========================================================================== #
#                                General Aliases                              #
# =========================================================================== #

# Defaults
alias grep="grep --color=auto"              # Grep with colors always
alias cat='ccat'                            # Colorized Cat
alias cp='cp -iv'                           # Preferred 'cp' implementation
alias mv='mv -iv'                           # Preferred 'mv' implementation
alias mkdir='mkdir -pv'                     # Preferred 'mkdir' implementation

# Watch
alias watch="watch "                        # Fix issue with watch alias computation
alias watch1="watch -n 1 "                  # Watch in 1s counters
alias watch3="watch -n 3 "                  # Watch in 3s counters
alias watch5="watch -n 5 "                  # Watch in 5s counters

# cd fixes
alias cd..='cd ../'                         # Go back 1 directory level (for fast typers)
alias ..='cd ../'                           # Go back 1 directory level
alias ...='cd ../../'                       # Go back 2 directory levels
alias .2='cd ../../'						            # Go back 2 directory levels
alias .3='cd ../../../'                     # Go back 3 directory levels

# List Directory aliases (ls)
alias ls='lsd'                              # Colorized, Sort Dirs on top
alias lsl='lsd --oneline'                   # Colorized, list view, show most, Sort Dirs on top
alias lsal='lsd --long'                     # Colorized, Detail View, Show All, Alphabetized
alias lst='lsd --tree --depth 2'            # Colorized, Tree View, 2 deep, show most
alias lsize='lsd -l -S --total-size'        # Colorized, Sort by Size
alias ldate="lsd -l -t -r"                  # Colorized, sort date, new at bottom

# General
alias please="fuck"			                    # Make fuck more pleasant
alias hr="hr \~ && hr = && hr \~"           # Horizontal Rule
alias cls="clear;echo 'Directory:';ls"      # Clear Screen and show directory
alias myip='curl ipinfo.io | jq'            # Public facing IP Address
alias console="minicom -D /dev/tty.usb* -b 9600"  # have good serial app

# Kubectl & Kubernetes
alias kci="kubectl cluster-info; kubectl get nodes; kubectl get namespaces"
alias kwho="kubectl config current-context"
alias kex="kubectl exec -i -t"
alias kns="kubens"
alias kctx="kubectx"

# Programming Aliases
alias python="python3"


# MacOS Specific
if [[ $OSTYPE == "darwin"* ]]; then
  alias code='/Applications/Visual\ Studio\ Code.app/Contents/Resources/app/bin/code'
  alias f='open -a Finder ./'
fi


# =========================================================================== #
#                            Additional Functions                             #
# =========================================================================== #


#   showa: to remind yourself of an alias (given some part of it)
#   -------------------------------------------------------------------
showa () { alias | grep "$@" }

#   mcd: Make a new directory and jump inside it
#   -------------------------------------------------------------------
mcd () { mkdir -p "$1" && cd "$1"; }    


#   flushdns: Flushes DNS on the current system
#   -------------------------------------------------------------------
flushdns () {

  if [[ $OSTYPE == "darwin"* ]]; then
    sudo dscacheutil -flushcache
    sudo killall -HUP mDNSResponder
  elif [[ $OSTYPE == "linux"* ]]; then
    if (( $+commands[resolvectl] )); then
      sudo resolvectl flush-caches
    else
      sudo systemd-resolve --flush-caches
    fi
  else
    echo "flushdns: unsupported OS: $OSTYPE" >&2
    return 1
  fi

  echo "Flushed the DNS Cache!"
}


#   claude: Makes claude always launch inside tmux.
#   -------------------------------------------------------------------
claude() {
  # Wrap only interactive top-level launches; subcommands and -p must stay plain for pipes/scripts.
  if [[ -z $TMUX && -z $CLAUDECODE && -z $CLAUDE_NO_TMUX && -t 0 && -t 1 ]] \
      && (( $+commands[tmux] )) \
      && [[ -z $1 || $1 == -* ]] \
      && (( ! ${@[(I)(-p|--print)]} )); then
    local name="claude-${${PWD:t}//[.:]/-}-$$"
    tmux new-session -s "$name" -c "$PWD" -- "${commands[claude]}" "$@"
  else
    command claude "$@"
  fi
}