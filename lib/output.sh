#!/usr/bin/env bash
set -euo pipefail

if tput colors &>/dev/null && (( $(tput colors) >= 8 )); then
    RESET=$(tput sgr0)
    BOLD=$(tput bold)
    DIM=$(tput dim)
    RED=$(tput setaf 1)
    GREEN=$(tput setaf 2)
    YELLOW=$(tput setaf 3)
    BLUE=$(tput setaf 4)
    MAGENTA=$(tput setaf 5)
    CYAN=$(tput setaf 6)
    WHITE=$(tput setaf 7)
else
    RESET="" BOLD="" DIM=""
    RED="" GREEN="" YELLOW="" BLUE="" 
    MAGENTA="" CYAN="" WHITE=""
fi

print_title() {
    echo "${BOLD}$*${RESET}"
}

print_divider() {
    echo "======================================="
}

print_info() {
    echo "- $*"
}

print_ok() {
    echo "${GREEN}$*${RESET}"
}

print_warning() {
    echo "${YELLOW}$*${RESET}"
}

print_error() {
    echo "${RED}$*${RESET}"
}

print_space() {
    echo -e "\n"
}
