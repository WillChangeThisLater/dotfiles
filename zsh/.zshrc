# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH
#
# I set this to get the auto complete logic working.
# However I ran into problems, so I just ended up
# symlinking the auto completer executable to /usr/local/bin
#export PATH=/usr/local/aws/bin/:$PATH
zmodload zsh/zprof

# Path to your oh-my-zsh installation.
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
#
# There are some that are installed w/ default ZSH
# See: https://github.com/ohmyzsh/ohmyzsh/wiki/Plugins
#
plugins=(git                         # preinstalled
         zsh-autosuggestions
         zsh-syntax-highlighting
         kube-ps1
       )

source "$ZSH/oh-my-zsh.sh"
set -o vi # set CLI to vim mode

# Apparently these lines help manage Node.js versions
# They take a while to run though so commenting them out
#
#if which brew >/dev/null; then
#    source $(brew --prefix nvm)/nvm.sh
#fi

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# environment variables
export NVM_DIR=~/.nvm
export TMUX_VERSION=3.3 # required for some esoteric commands in ~/.tmux.conf
export HISTSIZE=1000000 # https://unix.stackexchange.com/questions/273861/unlimited-history-in-zsh export SAVEHIST=1000000 # https://unix.stackexchange.com/questions/273861/unlimited-history-in-zsh
export EDITOR=vi        # MITM proxy
#export OS=$(sysctl -a | grep ostype | awk '{print $NF}')

# make atuin available
# maybe we don't need this?
# source ~/.atuin/bin/atuin

# aliases
# rename_branch is symlinked to /Users/paulwendt/utils/bash/rename_branch.sh
# push_branch just exists in /usr/local/bin. Not sure why I made it there
alias activate='source .venv/bin/activate'
alias mark='m=$(pwd)'
alias vi='nvim'
alias pip='pip3'
alias current_branch="git rev-parse --abbrev-ref HEAD"
alias k="kubectl"
alias urldecode='python3 -c "import sys, urllib.parse as ul; \
    print(ul.unquote_plus(sys.argv[1] if len(sys.argv) > 1 else sys.stdin.read()))"'
alias urlencode='python -c "import sys, urllib as ul; \
    print(ul.quote_plus(sys.argv[1] if len(sys.argv) > 1 else sys.stdin.read()))"'
alias recentgit='history | grep "git checkout -b" | grep -v history | tail -n 10'
alias clear='echo "use ctrl + l instead"'
alias lineless_history="history | gsed 's/^[0-9]\+[\*]\?\s\+//g'"
alias memory_hogs="find . -type f -exec ls -lh {} + 2>/dev/null | sort -rh -k5 | head -n 10"
alias chrome="/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome"
alias tempdir="cd $(mktemp -d)"
alias ipython="ipython --TerminalInteractiveShell.editing_mode=vi"
alias serve='python -m http.server 8888'
#alias dockershell="docker run -e DISPLAY=$DISPLAY -v /tmp/.X11-unix:/tmp/.X11-unix --rm -i -t --entrypoint=/bin/bash" # https://blog.ropnop.com/docker-for-pentesters/
alias dockershell="docker run --rm -i -t --entrypoint=/bin/bash" # https://blog.ropnop.com/docker-for-pentesters/
alias dockershellsh="docker run --rm -i -t --entrypoint=/bin/sh" # https://blog.ropnop.com/docker-for-pentesters/

# autocomplete stuff for k8s
# See https://kubernetes.io/docs/tasks/tools/included/optional-kubectl-configs-zsh/
#complete -F __start_kubectl k
#source <(kubectl completion zsh)

# autocomplete stuff for aws cli
# See: https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-completion.html
autoload bashcompinit && bashcompinit
autoload -Uz compinit && compinit
complete -C '/usr/local/bin/aws_completer' aws

# run a program behind mitmproxy
# this won't work with everything, but afaik it does work with:
#
#   - python
#   - curl
#   - wget
#   - aws
#
# reworked on 2/8/2024. i'm hoping to get more use out of this one now
function proxy() {
  # get mitmproxy PIDs
  # if there isn't a proxy running, exit
  proxy_pids=$(ps -x | grep mitmproxy | grep -v grep | awk '{print $1}')
  if [ -z $proxy_pids ]; then
    echo "no proxies running..."
    kill -INT $$
  fi

  # determine how many mitmproxy processes are running
  # if there's more than 1, bail out
  #
  # TODO: maybe at some point we want to make this selectable
  cnt_proxies=$(echo $proxy_pids | wc | awk '{print $1}')
  if [[ $cnt_proxies -gt 1 ]]; then
    echo "Too many proxies running ($cnt_proxies)"
    echo "$proxy_pids"
    kill -INT $$
  fi

  # figure out which port to use & spin up the appropriate command
  PORT=$(lsof -i -n -P -a -p $proxy_pids | grep -i listen | awk '{print $9}' | sed 's/^.*://g' | sort | uniq)
  if ! lsof -i -n -P | grep "$PORT" >/dev/null; then
    echo "Nothing listening on $PORT!"
  else
    echo "Running '${@:1}' using mitmproxy listening on port $PORT" >&2
    #http_proxy=http://localhost:"$PORT" https_proxy=https://localhost:"$PORT" SSL_CERT_FILE=/Users/paul.wendt/.mitmproxy/mitmproxy-ca-cert.pem REQUESTS_CA_BUNDLE=/Users/paul.wendt/.mitmproxy/mitmproxy-ca-cert.pem $@
    # TODO: for golang, the https proxy MUST use http://
    # not sure if this impacts other things...
    # NODE_EXTRA_CA_CERTS: node ignores SSL_CERT_FILE; needed for node CLIs (e.g. pi) to trust mitmproxy's CA
    local ca_cert="$HOME/.mitmproxy/mitmproxy-ca-cert.pem"
    http_proxy=http://localhost:"$PORT" https_proxy=http://localhost:"$PORT" SSL_CERT_FILE="$ca_cert" REQUESTS_CA_BUNDLE="$ca_cert" NODE_EXTRA_CA_CERTS="$ca_cert" $@
  fi
}

# kill all processes matching some pattern
# I use this all the time to kill rogue dagster processes
function assassinate {
  if [ -z "$1" ]; then
    echo "Requires argument"
  fi

  ps -e | grep -i "$1" | grep -v grep | awk '{print $1}' | xargs -I {} /bin/sh -c "echo 'kill -9 {}' && kill -9 {}"
}


# generates a SQL conditional from a list of things
#
# ```bash
# $ echo "a\nb\nc\nd\ne" | sql_conditional
# ('a', 'b', 'c', 'd', 'e')
# ```
#
# i almost never use this in practice though
function sql_conditional {
  cat | sed "s/^/'/g" | sed "s/$/'/g" | tr '\n', ',' | sed 's/,$/)/g' | sed 's/^/(/g' | tee /dev/stderr | pbcopy
} </dev/stdin

# rerun a command
# this has proven surprisingly useful
function rerun() {
  num="$1"
  if [ -z "$1" ]; then
    echo "No argument supplied"
  else
    cmd=$(history | egrep "^\s*$num\*?\s+" | awk '{$1=""; print $0}')
    echo $cmd
    eval "$cmd"
  fi
}


function dockershellhere() {
    dirname=${PWD##*/}
    docker run --rm -it --entrypoint=/bin/bash -v `pwd`:/${dirname} -w /${dirname} "$@"
}
function dockershellshhere() {
    dirname=${PWD##*/}
    docker run --rm -it --entrypoint=/bin/sh -v `pwd`:/${dirname} -w /${dirname} "$@"
}

for file in .zshrc-sensitive .zshrc-data-platform .zshrc-gpt .zsh-digraphs.sh; do
  if test -f ~/$file; then
    source ~/$file
  fi
done

# this was intended for getting X11 forwarding to a docker container working
# disabling for now...
#xhost +local:docker >/dev/null
#
if [[ "$OS" == "Linux" ]] then;
  # we should make sure xclip is installed here
  alias pbcopy="xclip -selection clipboard"
  alias pbpaste="xclip -selection clipboard -o"
fi

function execpod() {
  # this is a dumb approach for figuring out which column the
  # pods name are in
  firstCol=$(kubectl get pods $@ | head -n 1 | awk '{print $1}')
  if [[ "$firstCol" == "NAMESPACE" ]]; then
    nameIndex=2
  else
    nameIndex=1
  fi

  podName=$(kubectl get pods $@ | fzf | awk "{print \$$nameIndex}")
  if [[ $podName == "NAME" ]] || [[ $podName == "NAMESPACE" ]]; then
    echo "Invalid selection"
    exit 1
  fi

  # because namespace isn't a required argument, we need to do another
  # lookup to see which namespace the selected pod is in
  namespace=$(kubectl get pods $@ -o json | jq -r ".items[] | select(.metadata.name == \"$podName\") | .metadata.namespace")

  # (attempt to) exec in
  echo "kubectl exec $podName -n $namespace -it -- /bin/bash"
  kubectl exec $podName -n $namespace -it -- /bin/bash
}

# screws with command history scroll
#eval "$(atuin init zsh)"
#
function document() {
  echo '```bash'
  echo "> $*"
  "$@"
  echo '```'
}

alias screenshot='echo ~/screenshots/"$(ls -t1 ~/screenshots/ | head -n 1)"'

# ~/.zshrc profiling
# comment back in if shell startup is slow and you want to see why
#zprof
#

# debug
debug() {
  numLines=20
  tmux capture-pane -pS -"$numLines" > /tmp/screenshot.txt
  cat <<EOF
Debugging. It might take 10-15 seconds for a response to appear
If you think the prompt is wrong check /tmp/prompt.txt"
If you want to change the prompt check ~/.bashrc

EOF

  cat << EOF > /tmp/prompt.txt
Output from a terminal session is below.
I'd like you to help debug it

Step by step, walk through how to debug the most recent
error in the terminal session.
Be simple. Use clear language. Be concise. Provide commands
the user can run to debug and fix the error if you can.

Focus on the last error in the session. Mention relevant errors
from earlier in the session only if they are relevant.

If you think there are no errors, explain why you think that.

Some times the error might not be obvious, and you will
have to use reasoning to figure out what the confusion is.
For instance, although the bash output below has no explicit
errors, it is clear from the context that the user is confused
why the pgrep command for a PID returns no results, while a
combination of 'ps -a' and grep indicates the PID exists.

\`\`\`bash
[arch@archlinux link-embedder]$ pgrep 1757501
[arch@archlinux link-embedder]$ ps -a | grep 1757501
1757501 pts/11   00:00:00 sleep
\`\`\`

Just to reiterate: only focus on THE MOST RECENT error.
For instance, if you see a session like this

\`\`\`bash
[arch@archlinux tmp]$ l
-bash: l: command not found
[arch@archlinux tmp]$ cat /var/sock/d
cat: /var/sock/d: No such file or directory
\`\`\`

ONLY focus on the most recent error (cat: /var/sock/d: No such file or directory)
Do NOT comment on the '-bash: l: command not found' error UNLESS it relates
to the (cat: /var/sock/d: No such file or directory) error in some way.

\`\`\`bash
$(cat /tmp/screenshot.txt)
\`\`\`
EOF

cat /tmp/prompt.txt | lm
}

# TODO: not sure why i have to comment this out
#. "$HOME/.atuin/bin/env"
eval "$(atuin init zsh --disable-up-arrow)"

. "$HOME/.local/bin/env"

okta() {
  # use a subshell to supress messages
  PROFILES="/Users/paul.wendt/personal-repos/okta-login/profiles.json"
  (/bin/bash /Users/paul.wendt/personal-repos/okta-login/okta_login.sh /Users/paul.wendt/personal-repos/okta-login/profiles.json >/tmp/okta.log 2>&1 &)
}

aws_login() {
  PROFILES="/Users/paul.wendt/personal-repos/okta-login/profiles.json"
  /Users/paul.wendt/personal-repos/okta-login/aws_login.sh "$1" "$PROFILES"
}

# apparently nvm needs this
export NVM_DIR="$HOME/.nvm"
[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"  # This loads nvm
[ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"  # This loads nvm bash_completion

# apparently this configured dex to use saml2aws
export SS_DEFAULT_SAML_APP=saml2aws

alias site-scrape="lynx -dump"

alias dev="source /Users/paul.wendt/venvs/dev/.venv/bin/activate"

# add ~/go/bin to PATH
export PATH="$HOME/go/bin:$PATH"


# add rust to PATH
export PATH="$HOME/.cargo/bin:$PATH"



# Added by Windsurf
# export PATH="/Users/paul.wendt/.codeium/windsurf/bin:$PATH"  # mac-only path, dead on linux

# other things
alias fs="osascript /Users/paul.wendt/personal-repos/apple-scripts/firefox-screenshot.applescript"


# BEGIN opam configuration
# This is useful if you're using opam as it adds:
#   - the correct directories to the PATH
#   - auto-completion for the opam binary
# This section can be safely removed at any time if needed.
[[ ! -r '/Users/paul.wendt/.opam/opam-init/init.zsh' ]] || source '/Users/paul.wendt/.opam/opam-init/init.zsh' > /dev/null 2> /dev/null
# END opam configuration

# llm needs this
export AWS_REGION=us-east-1
alias s='source .venv/bin/activate'

# tellr: tell | llm "cleanup"
#alias tellr='tell | llm "this is a text to speech transcript from a user. clean up this transcript. remove fillers such as like and um. fix grammar when needed. also respond to user directives. if a user tells you to forget something, forget it. if a user tells you to reformat a specific thought, reformat it, etc. do NOT provide any comments on what changes you make - edit the transcript as if it were in the users words"'
#alias codex='codex --dangerously-bypass-approvals-and-sandbox'
#alias firefox="/Applications/Firefox.app/Contents/MacOS/firefox"

# Start ssh-agent if not already running
if ! pgrep -u "$USER" ssh-agent > /dev/null; then
    eval "$(ssh-agent -s)"
    sleep 1
fi

# make sure SSH_AUTH_SOCK is set
if [[ -z "$SSH_AUTH_SOCK" ]]; then
    export SSH_AUTH_SOCK=$(find /tmp -type s -name "agent.*" 2>/dev/null | head -n 1)  # Get the first matching socket
fi

# Add all SSH keys in ~/.ssh including GitHub key
# For shell globbing: don't complain if one of the expansions below does not return anything
setopt +o nomatch
for key in ~/.ssh/*.pem ~/.ssh/id_rsa ~/.ssh/id_ed25519 ~/.ssh/github; do
    [ -f "$key" ] && ssh-add "$key" >/dev/null 2>&1
done
setopt -o nomatch

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

alias fp="files-to-prompt"

alias recent_screenshot='ls -t ~/Pictures/Screenshots | head -n 1 | xargs -I {} echo ~/Pictures/Screenshots/{}'

# bun completions
[ -s "/home/paul/.bun/_bun" ] && source "/home/paul/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# lynx
alias lynx="lynx -cfg ~/.config/lynx/lynx.cfg --cookies=off" # can add '-lss ~/.config/lynx/custom.lss' but not sure i like custom styling
#export TERM="kitty"

export PATH=/usr/local/cuda-13.0/bin:$PATH
export LD_LIBRARY_PATH=/usr/local/cuda-13.0/lib64:$LD_LIBRARY_PATH

# pi dictation: use quantized whisper tiny model (~3.4x faster than base.en on this box).
# Note: this model is quantized (q5_1) — known trade off: slightly worse accuracy
# on rare/unusual words in exchange for the speed.
export PI_DICTATION_BACKEND="whisper-cli -m ~/.pi/agent/models/ggml-tiny.en-q5_1.bin -nt {file}"

# bork: hostile AI bug-hunting tool — now nix-profile managed (nix-config)
# bork() { "$HOME/.local/bin/bork" "$@"; }

# REA (reverse-engineer-anything) — Ghidra backend
export GHIDRA_INSTALL_DIR="$HOME/tools/ghidra"
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64

# dev-pi priority (plan B tuning): nvm bin outranks the nix profile on Ubuntu.
# On NixOS there's no nvm, so bare `pi` falls through to the nix build.
command -v nvm >/dev/null 2>&1 && export PATH="$(dirname "$(nvm which current 2>/dev/null)"):$PATH"
