#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
for profile in Debian/*.bashrc RHEL/*.bashrc; do
    bash -n "$profile"
done
for profile in Debian/*.zshrc macOS/*.zshrc; do
    zsh -fn "$profile"
done
echo "Shell syntax checks passed"
