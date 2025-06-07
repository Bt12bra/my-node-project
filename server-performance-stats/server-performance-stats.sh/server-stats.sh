#!/bin/bash

# server-stats.sh
# Script to analyze basic server performance stats on a Linux system

# Ensure the script is run with bash
if [ -z "$BASH" ]; then
    echo "Error: This script must be run with bash"
    exit 1
fi

# Function to print section headers
print_header() {
    echo "=== $1 ==="
}

# Function to get total CPU usage
get_cpu_usage() {
    print_header "Total CPU Usage"
    # Use top in batch mode if available, otherwise fallback to wmic
    if command -v top >/dev/null 2>&1; then
        cpu_idle=$(top -bn1 | grep "%Cpu(s)" | awk '{print $8}')
        cpu_used=$(echo "100 - $cpu_idle" | bc 2>/dev/null || echo "N/A")
        echo "CPU Used: ${cpu_used}%"
        echo "CPU Idle: ${cpu_idle}%"
    else
        echo "CPU Usage: top command not available in Git Bash"
        # Fallback to Windows wmic
        wmic cpu get loadpercentage | grep -v LoadPercentage | awk '{print "CPU Used: "$1"%"}'
    fi
}

# Function to get total memory usage
get_memory_usage() {
    print_header "Total Memory Usage"
    if command -v free >/dev/null 2>&1; then
        mem_info=$(free -h | grep Mem)
        total_mem=$(echo "$mem_info" | awk '{print $2}')
        used_mem=$(echo "$mem_info" | awk '{print $3}')
        free_mem=$(echo "$mem_info" | awk '{print $4}')
        mem_percent=$(free | grep Mem | awk '{printf "%.2f", $3/$2 * 100}')
        echo "Total Memory: $total_mem"
        echo "Used Memory: $used_mem ($mem_percent%)"
        echo "Free Memory: $free_mem"
    else
        echo "Memory Usage: free command not available in Git Bash"
        # Fallback to Windows systeminfo
        systeminfo | grep "Total Physical Memory" | awk '{print "Total Memory: "$4" MB"}'
        systeminfo | grep "Available Physical Memory" | awk '{print "Free Memory: "$4" MB"}'
        systeminfo | grep "Virtual Memory: In Use" | awk '{print "Used Memory: "$4" MB"}'
    fi
}

# Function to get total disk usage
get_disk_usage() {
    print_header "Total Disk Usage"
    if command -v df >/dev/null 2>&1; then
        disk_info=$(df -h / | tail -n 1)
        total_disk=$(echo "$disk_info" | awk '{print $2}')
        used_disk=$(echo "$disk_info" | awk '{print $3}')
        free_disk=$(echo "$disk_info" | awk '{print $4}')
        disk_percent=$(echo "$disk_info" | awk '{print $5}' | tr -d '%')
        echo "Total Disk: $total_disk"
        echo "Used Disk: $used_disk ($disk_percent%)"
        echo "Free Disk: $free_disk"
    else
        echo "Disk Usage: df command not available in Git Bash"
        # Fallback to Windows dir
        echo "Disk usage not fully supported in Git Bash. Check C: drive manually."
    fi
}

# Function to get top 5 processes by CPU usage
get_top_cpu_processes() {
    print_header "Top 5 Processes by CPU Usage"
    if command -v ps >/dev/null 2>&1; then
        ps -eo pid,ppid,cmd,%cpu --sort=-%cpu | head -n 6 | tail -n 5 | awk '{print "PID: "$1" | PPID: "$2" | CMD: "$3" | CPU: "$4"%"}'
    else
        echo "Process List: ps command not available in Git Bash"
        # Fallback to Windows tasklist
        tasklist /FO CSV /NH | sort -r -k 4 -t "," | head -n 5 | awk -F',' '{print "PID: "$2" | CMD: "$1" | CPU: "$4" KB"}'
    fi
}

# Function to get top 5 processes by memory usage
get_top_mem_processes() {
    print_header "Top 5 Processes by Memory Usage"
    if command -v ps >/dev/null 2>&1; then
        ps -eo pid,ppid,cmd,%mem --sort=-%mem | head -n 6 | tail -n 5 | awk '{print "PID: "$1" | PPID: "$2" | CMD: "$3" | Memory: "$4"%"}'
    else
        echo "Process List: ps command not available in Git Bash"
        # Fallback to Windows tasklist
        tasklist /FO CSV /NH | sort -r -k 5 -t "," | head -n 5 | awk -F',' '{print "PID: "$2" | CMD: "$1" | Memory: "$5" KB"}'
    fi
}

# Function to get additional system stats (stretch goal)
get_additional_stats() {
    print_header "Additional System Stats"
    # OS Version
    echo "OS Version: Windows $(systeminfo | grep "OS Version" | awk -F': ' '{print $2}')"
    
    # Uptime (approximate, as uptime command may not be available)
    if command -v uptime >/dev/null 2>&1; then
        uptime_info=$(uptime -p)
        echo "System Uptime: $uptime_info"
    else
        echo "System Uptime: Not available in Git Bash"
    fi

    # Load Average (not applicable on Windows, skip or use alternative)
    echo "Load Average: Not supported in Git Bash"

    # Logged-in Users
    if command -v who >/dev/null 2>&1; then
        logged_users=$(who | wc -l)
        echo "Logged-in Users: $logged_users"
        who | awk '{print "  - "$1" (TTY: "$2", From: "$3", Login: "$4")"}'
    else
        echo "Logged-in Users: Not supported in Git Bash"
        # Fallback to Windows net user
        net user | grep "User accounts" -A 10 | tail -n +2 | awk '{print "  - "$1}'
    fi

    # Failed Login Attempts (not supported in Git Bash)
    echo "Failed Login Attempts: Not supported in Git Bash (requires lastb and /var/log/btmp)"
}

# Main execution
echo "Server Performance Stats - $(date)"
echo "===================================="
get_cpu_usage
echo
get_memory_usage
echo
get_disk_usage
echo
get_top_cpu_processes
echo
get_top_mem_processes
echo
get_additional_stats

exit 0
