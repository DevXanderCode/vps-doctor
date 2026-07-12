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



get_load_average_status() {
    read -r local load1 load5 load15 <<< "$(get_load_avg)"
    local cpu_count=$(get_cpu_count)

    is_cpu_threshold=$(awk -v load="$load1" -v cpu="$cpu_count" 'BEGIN {print (load > cpu) ? 1 : 0}')

    if (( $is_cpu_threshold == 0 )); then
        print_ok "- Load average: OK (1min: $load1, $cpu_count cores)"
    else
        print_warning "- Load average: Warning (1min: $load1 exceed $cpu_count cores)"
    fi
}


system() {
    print_title "System"
    print_divider 

    get_hostname
    get_os
    get_uptime
    get_load_average_status
}

# System
# - Hostname: server-01
# - OS: Ubuntu 24.04
# - Uptime: 12 days
# - Load average: OK