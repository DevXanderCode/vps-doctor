get_ip_status() {
    if curl -s -m 3 https://ifconfig.me >/dev/null; then
        print_info "Public IP: detected"
    else
        print_info "Public IP: not detected"
    fi
}

get_firewall_status() {
    if ! command -v ufw >/dev/null 2>&1; then
        print_info "UFW inactive"
        exit 0
    fi
    if sudo ufw status >/dev/null 2>&1; then
        print_info "UFW active"
    else 
        print_info "UFW inactive"
    fi

    if command -v ufw >/dev/null 2>&1; then
        if sudo ufw status >/dev/null 2>&1; then
            print_info "UFW active"
        else 
            print_info "UFW inactive"
        fi
    else 
        print_info "UFW inactive"
    fi
}


network() {
    print_title "Network"
    get_ip_status

    get_firewall_status
}


# Network
# - Public IP: detected
# - Open ports: 22, 80, 443
# - Firewall: UFW active