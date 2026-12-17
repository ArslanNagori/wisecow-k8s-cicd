#!/bin/bash
# Application Health Checker
# Tells if an application is UP or DOWN by checking its HTTP status code.
# Run: bash health_check.sh http://localhost:4499

# URL to check. If none is given, check Wisecow on this machine
URL=${1:-http://localhost:4499}
LOG_FILE="health_check.log"

# get only the status code (-L follows redirects, -k allows self-signed certificate, wait max 5 seconds)
STATUS=$(curl -s -k -L -o /dev/null -w "%{http_code}" --max-time 5 "$URL")

TIME=$(date "+%Y-%m-%d %H:%M:%S")

# 200 means OK. 000 means no reply at all
if [ "$STATUS" = "200" ]; then
    echo "$TIME - $URL is UP (status code $STATUS)" | tee -a "$LOG_FILE"
    exit 0
else
    echo "$TIME - $URL is DOWN (status code $STATUS)" | tee -a "$LOG_FILE"
    exit 1
fi
