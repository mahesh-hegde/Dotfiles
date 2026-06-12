# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=100000
HISTTIMEFORMAT="%c: "

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ "$OSTYPE" = "linux-gnu" ]; then
	if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    	debian_chroot=$(cat /etc/debian_chroot)
	fi
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
    xterm-color|*-256color) color_prompt=yes;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
	# We have color support; assume it's compliant with Ecma-48
	# (ISO/IEC-6429). (Lack of such support is extremely rare, and such
	# a case would tend to support setf rather than setaf.)
	color_prompt=yes
    else
	color_prompt=
    fi
fi

if [[ "$OSTYPE" = "linux-gnu" ]]; then
	if [ "$color_prompt" = yes ]; then
		PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\] \n$ '
	else
		PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
	fi
	unset color_prompt force_color_prompt
fi

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm*|rxvt*)
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
    ;;
*)
    ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
alias ll='ls -l'
alias la='ls -A'
alias l='ls -CF'

alias ..='cd ..'

P() {
	if [[ -z "$1" ]]
	then
		popd
	else
		pushd "$1"
	fi
}

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

## Make prompt display error code
prompt_show_ec () {
 # Catch exit code
 ec=$?
 # Display exit code in red text unless zero
 if [ $ec -ne 0 ];then
  echo -e "\033[31m[$ec]\033[0m"
 fi
}
PROMPT_COMMAND="prompt_show_ec; $PROMPT_COMMAND"

md() {
	mkdir -p $1
	cd $1
}

alias ..="cd .."
alias ...="cd ../.."

## Up navigation in directory tree
up() {
	# go to dir with name
	d=$PWD
	b=$(basename $d)
	while [[ "$b" != $1* ]]
	do
		d=$(dirname "$d")
		if [[ "$d" = "/" ]]
		then
			echo "No such dir!"
			return 1
		fi
		b=$(basename "$d")
	done
	echo "$d"
	cd "$d"
}

# Colors
default=$(tput sgr0)
red=$(tput setaf 1)
green=$(tput setaf 2)
purple=$(tput setaf 5)
orange=$(tput setaf 9)

# Less colors for man pages
export PAGER=less
# Begin blinking
export LESS_TERMCAP_mb=$red
# Begin bold
export LESS_TERMCAP_md=$orange
# End mode
export LESS_TERMCAP_me=$default
# End standout-mode
export LESS_TERMCAP_se=$default
# Begin standout-mode - info box
export LESS_TERMCAP_so=$purple
# End underline
export LESS_TERMCAP_ue=$default
# Begin underline
export LESS_TERMCAP_us=$green

bashrc_edit() {
	vim ~/.bashrc
	source ~/.bashrc
}

# git aliases
alias Gs='git status -s'
alias Gl='git log'
alias Gls='git log --stat'
alias Gd='git diff --minimal'
alias Gds='git diff --staged --minimal'
alias Gsw='git show'
alias Gp='git push'

# go doc
gd() {
	go doc --all $@ | less
}

## ytdlp download playlist with subs
ytdlp-download-playlist() {
	yt-dlp --write-auto-subs --sub-langs="en.*" --embed-subs --embed-metadata --format 22 $@
}

# Options to fzf command
export FZF_COMPLETION_OPTS='--border --info=inline'

# Use fd (https://github.com/sharkdp/fd) instead of the default find
# command for listing path candidates.
# - The first argument to the function ($1) is the base path to start traversal
# - See the source code (completion.{bash,zsh}) for the details.
_fzf_compgen_path() {
  fdfind --hidden --follow --exclude ".git" . "$1"
}

# Use fd to generate the list for directory completion
_fzf_compgen_dir() {
  fdfind --type d --hidden --follow --exclude ".git" . "$1"
}

# (EXPERIMENTAL) Advanced customization of fzf options via _fzf_comprun function
# - The first argument to the function is the name of the command.
# - You should make sure to pass the rest of the arguments to fzf.
_fzf_comprun() {
  local command=$1
  shift

  case "$command" in
    cd)           fzf "$@" --preview 'tree -C {} | head -200' ;;
    export|unset) fzf "$@" --preview "eval 'echo \$'{}" ;;
    ssh)          fzf "$@" --preview 'dig {}' ;;
    *)            fzf "$@" ;;

  esac
}

if [[ "$OSTYPE" = "linux-gnu" ]];
then
	_fzf_completion_script=/usr/share/doc/fzf/examples/completion.bash
	[[ -f $_fzf_completion_script ]] && source $_fzf_completion_script
	source /usr/share/doc/fzf/examples/key-bindings.bash
fi

eval "$(gh completion -s bash)"

## Alias for dotfile management.
## https://news.ycombinator.com/item?id=11071754

if [[ "$OSTYPE" = msys ]]; then
	_dotfile_dir="$HOME/AppData/Local/Configuration"
else
	_dotfile_dir="$HOME/Code/Dotfiles"
fi

alias config="git --git-dir=$_dotfile_dir --work-tree=$HOME"

## TODO: Replace this by $LOCAL_DIR/diaspora/unsynced/bash_init_scripts
if [[ "$OSTYPE" = msys ]]; then
	_aux_script_dir=$HOME/AppData/Local/BashScripts
else
	_aux_script_dir=$HOME/.local/bash_scripts
fi

if [[ -d "$_aux_script_dir" ]]; then
	for custom_script in $_aux_script_dir/*; do
		[[ -f "$custom_script" ]] && source $custom_script
	done
fi

if [[ -d "${_aux_script_dir}/${HOSTNAME}" ]]; then
	for host_specific_script in $_aux_script_dir/$HOSTNAME/*; do
		[[ -f "$host_specific_script" ]] && source $host_specific_script
	done
fi

alias k=kubectl
complete -o default -F __start_kubectl k

export USE_PROMPTSYNTH=${USE_PROMPTSYNTH:-1}
export USE_BASH_GIT_PROMPT=${USE_BASH_GIT_PROMPT:-0}
if [[ -f "$HOME/.local/bin/promptsynth" ]] && [[ "$USE_PROMPTSYNTH" -ne 0 ]]
then
	__remove_suffix=' \n$ '
	PS1_NONL="${PS1%"${__remove_suffix}"}"
	export PS1="${PS1_NONL} "'$(promptsynth)\n$ '
elif [[ -f "$HOME/.local/bash-git-prompt/gitprompt.sh" ]] && [[ "$USE_BASH_GIT_PROMPT" -ne 0 ]]
then
	GIT_PROMPT_FETCH_REMOTE_STATUS=0
	GIT_PROMPT_ONLY_IN_REPO=1
	source ~/.local/bash-git-prompt/gitprompt.sh
	## use clone command: git clone https://github.com/magicmonty/bash-git-prompt.git ~/.bash-git-prompt --depth=1
else
	echo "Using default git prompt"
	source /etc/bash_completion.d/git-prompt
	export GIT_PS1_SHOWDIRTYSTATE=1
	export GIT_PS1_SHOWUPSTREAM="verbose"
	export GIT_PS1_SHOWCOLORHINTS=1
	export GIT_PS1_SHOWUNTRACKEDFILES=1
	__remove_suffix=' \n$ '
	PS1_NONL="${PS1%"${__remove_suffix}"}"
	export PS1="${PS1_NONL} "'${orange}$(__git_ps1 [%s])${default} \n$ '
fi
export GIT_PROMPT_THEME="Custom"

vnvmake() {

	python -m venv .venv
	echo ".venv" >> .git/info/exclude
}

vnv() {
	source .venv/bin/activate
}

if [[ -e /usr/bin/fdfind ]]; then
	alias fd="fdfind"
fi

## Commands for my usual MySQL setups

mysqlup() {
	source ~/.local/unshared/mysql_vars.env
	_repo_root=$(git rev-parse --show-toplevel) && \
	docker compose -f $_repo_root/tool/mysql-compose.yml up -d $@
}

mysqldown() {
	source ~/.local/unshared/mysql_vars.env
	_repo_root=$(git rev-parse --show-toplevel) && \
	docker compose -f $_repo_root/tool/mysql-compose.yml down $@
}

mysqlcli() {
	source ~/.local/unshared/mysql_vars.env
	mycli -D appdb -u $MYSQL_USER -h 127.0.0.1 -p "$MYSQL_PASSWORD"
}

## Commands for my usual PG setups

postgresup() {
	source ~/.local/unshared/postgres_vars.env
	_repo_root=$(git rev-parse --show-toplevel) && \
	docker compose -f $_repo_root/tool/postgres-compose.yml up -d $@
}

postgresdown() {
	source ~/.local/unshared/postgres_vars.env
	_repo_root=$(git rev-parse --show-toplevel) && \
	docker compose -f $_repo_root/tool/mysql-compose.yml down $@
}

postgrescli() {
	source ~/.local/unshared/postgres_vars.env
	pgcli --port 5432 --dbname ${1?"DB NAME NEEDED"} -u $POSTGRES_USER -h 127.0.0.1
		# "$POSTGRES_PASSWORD"
}

## Single letter aliases for most common commands
alias py="python3"
alias g="git"
alias d="docker"

if [ "$OSTYPE" = "linux-gnu" ]; then
	alias pbcopy="xsel -ib"
	alias pbpaste="xsel -ob"
fi


#THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"

## TODO: add this to profile
export PATH="$PATH:/home/mahesh/.local/share/gem/ruby/3.0.0/bin"

function docker_ollama() {
docker run -d -v $HOME/.ollama:$HOME/.ollama -e HOME -u "$(id -u):$(id -g)" -p 11435:11434 --name ollama ollama/ollama
}

activate-oneapi() {
  source /opt/intel/oneapi/setvars.sh
}

export EDITOR="code --wait --new-window"
if [[ -e $HOME/.cargo/env ]]; then
  . "$HOME/.cargo/env"
fi

complete -C `which aws_completer` aws || true


export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
