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

resources() {
    print_title "Resources"
    get_disk_usage
}


# Resources
# - Disk usage: 68% OK
# - Memory usage: 74% WARNING
# - Swap: Enabled