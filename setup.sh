#!/usr/bin/env bash

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
#                                                                   #
#  File:        setup.sh                                            #
#  Description: Automate the setup of various configurations.       #
#                                                                   #
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Get the absolute path for the dotfiles directory
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"

# Get the file path to the user's .config directory
CONFIG_DIR=$HOME/.config

# Prompts the user with a yes or no question
yes_no () {
  local prompt=$1
  local yes="^(^[yY][eE][sS]|^[yY]?)$"

  read -rp "$prompt (Y/n): " answer
  [[ -z "$answer" ]] || [[ "$answer" =~ $yes ]]
}

# Creates a symlink from the target (existing path) to the link
link() {
  local target=$1
  local link=$2
  
  printf "Creating link:\n  From: %s\n  To: %s\n\n" \
    "$target" \
    "$link"

  if [[ -f "$link" ]]; then
    printf "%s already exists.\n" "$link"
    if yes_no "Would you like to view the existing file?"; then
      printf "\n"
      printf "%0.s-" $(seq 1 "$(tput cols)")
      printf "\n\n%s\n\n" "$(cat "$link")"
      printf "%0.s-" $(seq 1 "$(tput cols)")
      printf "\n\n"
    fi
    if yes_no "Would you like to overwrite this file?"; then
      rm "$link"
    else
      printf "Skipping %s...\n\n" "$target"
      return 1
    fi
  fi
  
  ln -s "$target" "$link"
  printf "Successfully created link.\n\n"
}

setup_bash() {
  link "$DOTFILES_DIR"/bash/bash_profile "$HOME"/.bash_profile
  if link "$DOTFILES_DIR"/bash/bash_aliases "$HOME"/.bash_aliases; then
    printf "Run the following to reload your profile:\n"
    printf "  source ~/.bash_profile\n"
  fi
}

setup_git() {
  mkdir -p "$CONFIG_DIR"/git
  link "$DOTFILES_DIR"/git/config "$CONFIG_DIR"/git/config
  read -rp "Enter an email address to use with git: " email
  git config --global user.email "$email"
  printf "\n"
}

setup_tmux() {
  mkdir -p "$CONFIG_DIR"/tmux
  link "$DOTFILES_DIR"/tmux/tmux.conf "$CONFIG_DIR"/tmux/tmux.conf
  link "$DOTFILES_DIR"/tmux/tmux-new.sh "$CONFIG_DIR"/tmux/tmux-new.sh
}

setup_vim() {
  mkdir -p "$CONFIG_DIR"/vim
  link "$DOTFILES_DIR"/vim/vimrc "$CONFIG_DIR"/vim/vimrc
  if yes_no "Install Catppuccin colour scheme?"; then
    git clone "https://github.com/catppuccin/vim.git" "$CONFIG_DIR"/vim/cat-temp &> /dev/null
    mkdir -p "$CONFIG_DIR"/vim/colors
    cp "$CONFIG_DIR"/vim/cat-temp/colors/* "$CONFIG_DIR"/vim/colors/.
    printf "Installed the following files in %s:\n" "$CONFIG_DIR"/vim/colors
    printf "%s\n\n" "$(find "$CONFIG_DIR"/vim/cat-temp/colors -type f -exec basename {} \; | sed 's/^/  /')"
    rm -rf "$CONFIG_DIR"/vim/cat-temp
  fi
}

main() {
  printf "Setting up in %s...\n\n" "$HOME"

  while true; do
    printf "Select the configuration to install:\n"
    printf "  1. bash\n"
    printf "  2. git\n"
    printf "  3. tmux\n"
    printf "  4. vim\n"
    printf "  a. all\n"
    printf "  q. quit\n\n"
    read -rp "--> " selection
    printf "\n"

    case $selection in
      "1"|"bash")
        printf "Installing bash configuration...\n\n"
        setup_bash
        ;;
      "2"|"git")
        printf "Installing git configuration...\n\n"
        setup_git
        ;;
      "3"|"tmux")
        printf "Installing tmux configuration...\n\n"
        setup_tmux
        ;;
      "4"|"vim")
        printf "Installing vim configuration...\n\n"
        setup_vim
        ;;
      "a"|"A"|"all")
        printf "Installing all configurations...\n\n"
        setup_bash
        setup_git
        setup_tmux
        setup_vim
        ;;
      "q"|"Q"|"quit")
        exit 0
        ;;
      *)
        printf "Invalid option '%s'\n\n" "$selection"
        ;;
    esac
  done
}

main "$@"
