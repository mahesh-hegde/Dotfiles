#!/bin/bash
set -e
GIT_CONFIG_DIR=$HOME/Code/Dotfiles
TMP_DIR=.config_tmp
git clone --separate-git-dir="$GIT_CONFIG_DIR" git@github.com:mahesh-hegde/Dotfiles $TMP_DIR
echo "Files are copied to $TMP_DIR"
echo "Git repository is in $GIT_CONFIG_DIR"
echo 'Run "config config status.showUntrackedFiles no" to not list untracked files in HOME'

