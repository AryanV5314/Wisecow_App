#!/bin/bash

# --- Configuration ---
# Pass the log file path as the first argument, or default to Nginx's default log
LOG_FILE="${1:-/var/log/nginx/access.log}"
TOP_N=5  # Number of top entries to show

# --- Validate Log File ---
if [[ ! -f "$LOG_FILE" ]]; then
    echo "Error: Log file '$LOG_FILE' not found."
    echo "Usage: $0 [path_to_access_log]"
    exit 1
fi

if [[ ! -r "$LOG_FILE" ]]; then
    echo "Error: No read permission for '$LOG_FILE'. Try running with sudo."
    exit 1
fi

# --- Gather Metrics ---
TOTAL_REQUESTS=$(wc -l < "$LOG_FILE")
TOTAL_404=$(awk '$9 == 404' "$LOG_FILE" | wc -l)

echo "=========================================="
echo "      Web Server Log Analysis Report      "
echo "=========================================="
echo "Log File       : $LOG_FILE"
echo "Generated On   : $(date '+%Y-%m-%d %H:%M:%S')"
echo "Total Requests : $TOTAL_REQUESTS"
echo "404 Errors     : $TOTAL_404"
echo "------------------------------------------"

echo ""
echo "Top $TOP_N Requested Pages:"
awk '{print $7}' "$LOG_FILE" | sort | uniq -c | sort -rn | head -n "$TOP_N" | \
    awk '{printf "  %-8s %s\n", $1, $2}'

echo ""
echo "Top $TOP_N Client IP Addresses:"
awk '{print $1}' "$LOG_FILE" | sort | uniq -c | sort -rn | head -n "$TOP_N" | \
    awk '{printf "  %-8s %s\n", $1, $2}'

echo ""
echo "Top $TOP_N 404 Not Found URLs:"
if (( TOTAL_404 > 0 )); then
    awk '$9 == 404 {print $7}' "$LOG_FILE" | sort | uniq -c | sort -rn | head -n "$TOP_N" | \
        awk '{printf "  %-8s %s\n", $1, $2}'
else
    echo "  None found!"
fi

echo ""
echo "=========================================="
