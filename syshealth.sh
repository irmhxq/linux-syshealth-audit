#!/usr/bin/env bash
#
# SysHealth - Lightweight Linux System Health & Triage Monitor
#

set -euo pipefail

# Define color codes
if [[ -t 1 ]]; then
    BOLD="\033[1m"
    BLUE="\033[34m"
    GREEN="\033[32m"
    YELLOW="\033[33m"
    RED="\033[31m"
    RESET="\033[0m"
else
    BOLD=""
    BLUE=""
    GREEN=""
    YELLOW=""
    RED=""
    RESET=""
fi

print_section() {
    printf "\n%b=== [%s] ===%b\n" "${BLUE}${BOLD}" "$1" "${RESET}"
}

# 1. Header & General Info
print_section "System Overview"
printf "%-15s: %s\n" "Hostname" "$(hostname -f 2>/dev/null || hostname)"
printf "%-15s: %s\n" "Kernel" "$(uname -r)"
if [[ -f /etc/os-release ]]; then
    # Extract PRETTY_NAME from os-release
    os_name=$(grep -E '^PRETTY_NAME=' /etc/os-release | cut -d= -f2 | tr -d '"')
    printf "%-15s: %s\n" "OS" "${os_name}"
fi
printf "%-15s: %s\n" "Date/Time" "$(date '+%Y-%m-%d %H:%M:%S %Z')"
printf "%-15s: %s\n" "Uptime" "$(uptime -p 2>/dev/null || uptime)"

# 2. CPU Load
print_section "CPU & Load Average"
if [[ -f /proc/loadavg ]]; then
    printf "Load Average (1, 5, 15 min): %s\n" "$(cut -d' ' -f1-3 /proc/loadavg)"
else
    uptime | awk -F'load average:' '{ print $2 }'
fi

# 3. Memory Usage
print_section "Memory Usage"
if command -v free >/dev/null 2>&1; then
    free -h --wide 2>/dev/null || free -h
else
    printf "%b'free' utility not found.%b\n" "${YELLOW}" "${RESET}"
fi

# 4. Storage & Filesystem Usage
print_section "Disk Usage (Physical Filesystems)"
if command -v df >/dev/null 2>&1; then
    # Exclude virtual and pseudo filesystems for cleaner output
    df -h -x tmpfs -x devtmpfs -x squashfs -x overlay 2>/dev/null || df -h
else
    printf "%b'df' utility not found.%b\n" "${YELLOW}" "${RESET}"
fi

# 5. Failed System Services
print_section "Failed Systemd Services"
if command -v systemctl >/dev/null 2>&1; then
    failed_units=$(systemctl --failed --no-legend 2>/dev/null || true)
    if [[ -z "${failed_units}" ]]; then
        printf "%b✔ No failed services found.%b\n" "${GREEN}" "${RESET}"
    else
        printf "%b%s%b\n" "${RED}" "${failed_units}" "${RESET}"
    fi
else
    printf "%b'systemctl' not available (non-systemd init system).%b\n" "${YELLOW}" "${RESET}"
fi

# 6. Active Listening Ports
print_section "Listening Ports (TCP/UDP)"
if command -v ss >/dev/null 2>&1; then
    if [[ "${EUID}" -ne 0 ]]; then
        printf "%bNote: Run as root/sudo to display process names and PIDs (-p).%b\n\n" "${YELLOW}" "${RESET}"
    fi
    ss -tuln
elif command -v netstat >/dev/null 2>&1; then
    netstat -tuln
else
    printf "%bNeither 'ss' nor 'netstat' is available.%b\n" "${YELLOW}" "${RESET}"
fi

# 7. Top Resource Consumers
print_section "Top 5 Memory-Consuming Processes"
ps -eo pid,user,%mem,%cpu,comm --sort=-%mem | head -n 6

printf "\n%b[Health Check Completed]%b\n\n" "${GREEN}${BOLD}" "${RESET}"
