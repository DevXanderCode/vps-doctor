get_hostname() {
    print_info "Hostname:  $(hostname)"
}

get_os() {
    print_info "OS: $(uname -s)"
}

get_uptime() {
    print_info "Uptime: $(uptime | awk '{print $3, $4}' | tr -d ",")"
}

get_load_avg() {
    if [[ -r /proc/loadavg ]]; then
        awk '{print $1, $2, $3}' /proc/loadavg
    elif command -v sysctl >/dev/null 2>&1; then
        sysctl -n vm.loadavg | tr -d '{}'
    else 
        echo "Unsupported Platform" >&2
        return 1
    fi
}

get_cpu_count() {
    if command -v nproc >/dev/null 2>&1; then
        nproc
    else
        sysctl -n hw.ncpu
    fi
}

read -r load1 load5 load15 <<< "$(get_load_avg)"
cpu_count=$(get_cpu_count)


system() {
    print_title "System"
    print_divider 

    get_hostname
    get_os
    get_uptime
}

# System
# - Hostname: server-01
# - OS: Ubuntu 24.04
# - Uptime: 12 days
# - Load average: OK