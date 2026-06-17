# ~/.profile: executed by the command interpreter for login shells.
# This file is not read by bash(1), if ~/.bash_profile or ~/.bash_login
# exists.
# see /usr/share/doc/bash/examples/startup-files for examples.
# the files are located in the bash-doc package.

# the default umask is set in /etc/profile; for setting the umask
# for ssh logins, install and configure the libpam-umask package.
#umask 022

# if running bash
if [ -n "$BASH_VERSION" ]; then
    # include .bashrc if it exists
    if [ -f "$HOME/.bashrc" ]; then
	. "$HOME/.bashrc"
    fi
fi

# set PATH so it includes user's private bin if it exists
if [ -d "$HOME/.local/bin" ] ; then
    PATH="$HOME/.local/bin:$PATH"
fi

custom_software=(
AndroidSdk/cmdline-tools/latest
intellij
flutter
protobuf
go
ollama
)

_add_local_path_to_end() {
	bin="$HOME/.local/$1/bin"
	export PATH=$PATH:$bin
}

_add_local_path_to_begin() {
	bin="$HOME/.local/$1/bin"
	export PATH=$bin:$PATH
}

# Add all custom installed applications
for i in ${custom_software[@]}
do
	_add_local_path_to_end $i
done

export ANDROID_SDK_ROOT=$HOME/.local/AndroidSdk/
if [ -d "$HOME/Code/Go" ]; then
  export GOPATH="$HOME/Code/Go"
  export PATH=$PATH:$GOPATH/bin:$HOME/.local/depot_tools/
fi
export MANPATH=~/.local/share/man:$MANPATH

test -f ~/.cargo/env && . "$HOME/.cargo/env"
umask 0027

# opam configuration
test -r /home/mahesh/.opam/opam-init/init.sh && . /home/mahesh/.opam/opam-init/init.sh > /dev/null 2> /dev/null || true
