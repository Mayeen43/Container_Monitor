#!/bin/bash

# ================== CONFIGURATION ==================
CONTAINERS=(
    scm-service-qa
    registration-service-qa
    rcm-service-qa
    radiology-service-qa
    opd-service-qa
    laboratory-service-qa
    gateway-service-qa
    file-service-qa
    clinical-service-qa
    authentication-service-qa
    accounting-service-qa
    discovery-service-qa
    eghealth-employee-portal-web-main-qa
)

OTHER_SCRIPT="/home/mayeen/script/sdc-up.sh"
# ==================================================

TOTAL=${#CONTAINERS[@]}

echo "$(date '+%Y-%m-%d %H:%M:%S'): Container monitor started. Checking every 10 minutes."

while true; do
    filters=$$   (printf -- '--filter name=%s ' "   $${CONTAINERS[@]}")
    running_count=$(docker ps $filters --format "{{.Names}}" | wc -l)
    not_running=$((TOTAL - running_count))

    echo "$(date '+%Y-%m-%d %H:%M:%S'): $running_count/$TOTAL monitored containers are running ($not_running stopped/exited)."

    if [ "$running_count" -eq 0 ]; then
        echo "$(date '+%Y-%m-%d %H:%M:%S'): ALL monitored containers are down! Starting recovery process..."
        bash "$OTHER_SCRIPT"
    fi

    sleep 600
done