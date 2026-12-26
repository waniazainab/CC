#!/usr/bin/env bash
# Checks backend HTTP health every 30 seconds
LOG="$HOME/health.log"
BACKENDS=("web-1:10.0.10.191" "web-2:10.0.10.14" "web-3:10.0.10.246")

while true; do
  for b in "${BACKENDS[@]}"; do
    name=${b%%:*}
    ip=${b##*:}
    if curl -fsS --max-time 5 -o /dev/null "http://$ip/"; then
      echo "$(date '+%F %T') OK    $name $ip" >> "$LOG"
    else
      echo "$(date '+%F %T') ALERT $name $ip is DOWN" | tee -a "$LOG" >&2
    fi
  done
  sleep 30
done
