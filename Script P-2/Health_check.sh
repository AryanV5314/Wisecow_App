#!/bin/bash

# --- Configuration ---
CPU_THRESHOLD=80
MEM_THRESHOLD=80
DISK_THRESHOLD=80
LOG_FILE="/var/log/system_health.log"

REQUIRED_PROCESSES=("cron" "systemd" "sshd")

# Fallback to local log file if user lacks write permission to /var/log
if ! touch "$LOG_FILE" 2>/dev/null; then
    LOG_FILE="./system_health.log"
fi

# --- Helper Function for Logging ---
log_alert() {
    local message="$1"
    local timestamp
    timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    echo "[$timestamp] ALERT: $message" | tee -a "$LOG_FILE"
}

# --- 1. Check CPU Usage ---
# Uses top in batch mode, averages over 2 samples for accuracy
cpu_idle=$(top -bn2 -d 0.5 | grep "Cpu(s)" | tail -n 1 | awk -F'id,' '{print $1}' | awk '{print $NF}')
cpu_usage=$(awk -v idle="$cpu_idle" 'BEGIN {printf "%.0f", 100 - idle}')

if (( cpu_usage > CPU_THRESHOLD )); then
    log_alert "High CPU usage detected: ${cpu_usage}% (Threshold: ${CPU_THRESHOLD}%)"
fi

# --- 2. Check Memory Usage ---
mem_usage=$(free | awk '/Mem:/ {printf "%.0f", ($3/$2) * 100}')

if (( mem_usage > MEM_THRESHOLD )); then
    log_alert "High Memory usage detected: ${mem_usage}% (Threshold: ${MEM_THRESHOLD}%)"
fi

# --- 3. Check Disk Space ---
# Checks the root (/) partition; modify '/' if you need to check other mounts
disk_usage=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')

if (( disk_usage > DISK_THRESHOLD )); then
    log_alert "High Disk usage on / partition: ${disk_usage}% (Threshold: ${DISK_THRESHOLD}%)"
fi

# --- 4. Check Running Processes ---
for process in "${REQUIRED_PROCESSES[@]}"; do
    if ! pgrep -x "$process" > /dev/null; then
        log_alert "Required process is NOT running: $process"
    fi
done

echo "$(date '+%Y-%m-%d %H:%M:%S') - Check complete. CPU: ${cpu_usage}% | Mem: ${mem_usage}% | Disk: ${disk_usage}%"
