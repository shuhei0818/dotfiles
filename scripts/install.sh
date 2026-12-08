#!/bin/zsh

set -euC

function setup_brew_env() {
    if [ -x /opt/homebrew/bin/brew ]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [ -x /usr/local/bin/brew ]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
}

function install_brew() {
    setup_brew_env
    if ! command -v brew >/dev/null 2>&1; then
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        setup_brew_env
    fi
}

function install_all() {
    make install
}

function create_link() {
    make deploy
}

function main() {
    install_brew
    install_all
    create_link
}

main
