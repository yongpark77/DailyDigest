#!/bin/bash
# DailyDigest Cron Wrapper
# Called by macOS LaunchAgent every day at 9:00 AM
# Sets up environment and delegates to run_daily_digest_integrated.sh

# --- Environment Setup ---
export PATH="$HOME/.local/bin:/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"
export HOME="/Users/ethanpark"

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# --- Logging ---
TODAY=$(date +"%Y-%m-%d")
LOG_DIR="$SCRIPT_DIR/logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/cron_${TODAY}.log"

exec > >(tee -a "$LOG_FILE") 2>&1

echo "============================================"
echo "DailyDigest Cron Run"
echo "Started: $(date '+%Y-%m-%d %H:%M:%S')"
echo "============================================"
echo ""

# --- Run the main pipeline ---
if ./run_daily_digest_integrated.sh; then
    echo ""
    echo "SUCCESS: DailyDigest completed at $(date '+%H:%M:%S')"
else
    EXIT_CODE=$?
    echo ""
    echo "FAILED: DailyDigest exited with code $EXIT_CODE at $(date '+%H:%M:%S')"
    exit $EXIT_CODE
fi

echo ""
echo "Log saved to: $LOG_FILE"
