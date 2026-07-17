get_disk_usage() {
    local DISK_THRESHOLD_WARNING=70
    local DISK_THRESHOLD_BAD=90
    local disk_usage_percent


    if [[ $(uname -s) == "Darwin" ]]; then
        disk_usage_percent=$(df -Ph "/System/Volumes/data" | awk 'NR==2 {gsub("%", "",$5); print $5}')
    elif [[ $(uname -s) == "Linux" ]]; then
        disk_usage_percent=$(df -Ph / | awk 'NR==2 {print $5}')
    else
        disk_usage_percent=0
        print_warning "Unsupported Platform"
        return 1
    fi

    if (( disk_usage_percent <= DISK_THRESHOLD_WARNING )); then
        print_ok "- Disk Usage: OK (Total disk capacity used: $disk_usage_percent%)"
    elif ((disk_usage_percent < DISK_THRESHOLD_BAD )); then
        print_warning "- Disk Usage: WARNING (Total disk capacity used: $disk_usage_percent%)"
    else 
        print_error "- Disk Usage: NOT GOOD (Total disk capacity used: $disk_usage_percent%)"
    fi
}

get_memory_usage() {
    local MEM_THRESHOLD_WARNING=70
    local MEM_THRESHOLD_BAD=90
    local mem_usage_percent

    case "$(uname -s)" in
        Linux)
            mem_usage_percent = $(free | awk '/Mem/ {printf "%.0f" $3/$2*100}');;
        Darwin)
            mem_usage_percent=$(vm_stat | awk '
            /Pages free:/ {gsub("\\.","",$3); free=$3}
            /Pages active:/ {gsub("\\.","",$3); active=$3}
            /Pages inactive:/ {gsub("\\.","",$3); inactive=$3}
            /Pages wired down:/ {gsub("\\.","",$3); wired=$3}
            /Pages occupied by compressor:/ {gsub("\\.","",$3); compressed=$3}
            END {used=active+wired+compressed;
            total=free+active+inactive+wired+compressed
            printf "%.0f", (used/total*100)
            }
            ') ;;
        *)
            mem_usage_percent=0
            print_error "Unsupported Platform"
            return 1 ;;
    esac

    if (( mem_usage_percent <= MEM_THRESHOLD_WARNING )); then
        print_ok "- Memory usage:  $mem_usage_percent% OK"
    elif (( mem_usage_percent > MEM_THRESHOLD_WARNING )); then
        print_warning "- Memory usage: $mem_usage_percent% WARNING"
    else
        print_error "- Memory usage: $mem_usage_percent% BAD"
    fi
}

check_swap() {
    local is_swap_enabled
    case "$(uname -s)" in
        Linux)
            is_swap_enabled=$(free | awk '/Swap:/ {print (($2 > 0) ? "Enabled" : "Disabled")}') ;;
        Darwin)
            is_swap_enabled=$(sysctl -n vm.swapusage | awk '{
            gsub("M","",$3);
            print (($3 > 0)? "Enabled": "Disabled")}') ;;
        *)
            is_swap_enabled="Undefined"
            print_error "Unsupported Platform"
            return 1 ;;
    esac

    print_info "Swap: $is_swap_enabled"
}

resources() {
    print_title "Resources"
    get_disk_usage
    get_memory_usage
    check_swap
}


# Resources
# - Disk usage: 68% OK
# - Memory usage: 74% WARNING
# - Swap: Enabled