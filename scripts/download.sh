#!/bin/bash

set -euC

DOTFILES_GITHUB="https://github.com/shuhei0818/dotfiles.git"
DOTFILES_TARBALL="https://github.com/shuhei0818/dotfiles/archive/main.tar.gz"
DOTPATH="$HOME/dotfiles"

function is_exists() {
    command -v "$1" >/dev/null 2>&1
}

function has_git() {
    is_exists "git" || return 1
    if [[ "$(uname)" == "Darwin" && "$(command -v git)" == "/usr/bin/git" ]]; then
        xcode-select -p >/dev/null 2>&1 || return 1
    fi
    return 0
}

function dotfiles_download() {
    if [ -d "$DOTPATH" ]; then
        echo "$DOTPATH: already exists" >&2
        exit 1
    fi

    echo "Downloading dotfiles..."

    if has_git; then
        git clone --recursive "$DOTFILES_GITHUB" "$DOTPATH"
    elif is_exists "curl" || is_exists "wget"; then
        local tmpdir
        tmpdir=$(mktemp -d)

        if is_exists "curl"; then
            curl -fsSL "$DOTFILES_TARBALL"
        elif is_exists "wget"; then
            wget -qO - "$DOTFILES_TARBALL"
        fi | tar xz -C "$tmpdir"

        if [ ! -d "$tmpdir/dotfiles-main" ]; then
            rm -rf "$tmpdir"
            echo "dotfiles-main: not found" >&2
            exit 1
        fi

        command mv -f "$tmpdir/dotfiles-main" "$DOTPATH"
        rm -rf "$tmpdir"
    else
        echo "curl or wget required" >&2
        exit 1
    fi
    echo "Success: Download"
}

function main() {
    dotfiles_download
    cd "${DOTPATH}"
    zsh ./scripts/install.sh
}

main
