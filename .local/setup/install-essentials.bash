#!/bin/sh
sudo apt install git build-essential cmake cmake-extras
sudo apt install clang clang-format clang-tidy clang-tools clangd bear
sudo apt install default-jdk default-jdk-doc maven
sudo apt install shellcheck irssi ipython3 python3-pip lcov httpie cloc tree \
	bash-completion fzf fd-find ripgrep tldr \
	apt-file jq
tldr -u
