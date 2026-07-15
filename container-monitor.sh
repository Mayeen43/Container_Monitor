#!/bin/bash

# List of containers to monitor (your application services only)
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
    employee-portal-web-main-qa
)

OTHER_SCRIPT="/home/mayeen/script/container-up.sh"

TOTAL=${#CONTAINERS[@]}

echo "$(date): Container monitor started. Checking every 10 minutes."

while true; do
    filters=$(printf -- '--filter name=%s ' "${CONTAINERS[@]}")

    running_count=$(docker ps $filters --format "{{.Names}}" | wc -l)

    not_running=$((TOTAL - running_count))

    echo "$(date): $running_count/$TOTAL monitored containers are running ($not_running stopped/exited)."

    if [ "$running_count" -eq 0 ]; then
        echo "$(date): ALL monitored containers are down! Executing recovery script: $OTHER_SCRIPT"
        bash "$OTHER_SCRIPT"
    fi

    sleep 600
done