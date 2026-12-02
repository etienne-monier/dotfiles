#!/usr/bin/env bash

set -u

battery_path=/sys/class/power_supply/BAT0
interval=30
last_threshold=100

while true; do
  if [[ -r "$battery_path/capacity" && -r "$battery_path/status" ]]; then
    capacity=$(<"$battery_path/capacity")
    status=$(<"$battery_path/status")

    if [[ "$status" == "Discharging" ]]; then
      threshold=""
      if (( capacity <= 7 )); then
        threshold=7
      elif (( capacity <= 10 )); then
        threshold=10
      elif (( capacity <= 20 )); then
        threshold=20
      fi

      if [[ -n "$threshold" ]] && (( threshold < last_threshold )); then
        urgency=normal
        (( threshold <= 10 )) && urgency=critical

        notify-send \
          -u "$urgency" \
          -a battery-alert \
          -h string:x-canonical-private-synchronous:battery-alert \
          -h int:value:"$capacity" \
          "Batterie faible : ${capacity}%" \
          "Branchez le chargeur."

        last_threshold=$threshold
      fi
    else
      last_threshold=100
    fi
  fi

  sleep "$interval"
done
