#!/usr/bin/env bash

set -u

levels=(▁ ▂ ▃ ▄ ▅ ▆ ▇ █)
declare -A first second

read_stats() {
  awk '/^cpu([0-9]+|) / { print $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11 }' /proc/stat
}

while read -r name user nice system idle iowait irq softirq steal guest guest_nice; do
  first["$name"]="$user $nice $system $idle $iowait $irq $softirq $steal"
done < <(read_stats)

sleep 0.25

while read -r name user nice system idle iowait irq softirq steal guest guest_nice; do
  second["$name"]="$user $nice $system $idle $iowait $irq $softirq $steal"
done < <(read_stats)

usage_for() {
  local name=$1
  local user nice system idle iowait irq softirq steal
  local user2 nice2 system2 idle2 iowait2 irq2 softirq2 steal2
  read -r user nice system idle iowait irq softirq steal <<< "${first[$name]}"
  read -r user2 nice2 system2 idle2 iowait2 irq2 softirq2 steal2 <<< "${second[$name]}"

  local total=$((user2 + nice2 + system2 + idle2 + iowait2 + irq2 + softirq2 + steal2 - user - nice - system - idle - iowait - irq - softirq - steal))
  local idle_delta=$((idle2 + iowait2 - idle - iowait))
  if (( total > 0 )); then
    echo $(( (total - idle_delta) * 100 / total ))
  else
    echo 0
  fi
}

global_usage=$(usage_for cpu)
(( global_usage < 0 )) && global_usage=0
(( global_usage > 100 )) && global_usage=100

if (( global_usage >= 90 )); then
  global_color="#f7768e"
  state=critical
elif (( global_usage >= 70 )); then
  global_color="#e0af68"
  state=warning
else
  global_color="#7dcfff"
  state=normal
fi

gauge=""
tooltip="CPU par cœur\n"
core=0
while [[ -n "${second[cpu$core]+set}" ]]; do
  usage=$(usage_for "cpu$core")
  (( usage < 0 )) && usage=0
  (( usage > 100 )) && usage=100

  level=$(( usage * 8 / 101 ))
  if (( usage >= 90 )); then
    color="#f7768e"
  elif (( usage >= 70 )); then
    color="#e0af68"
  else
    color="#7dcfff"
  fi

  gauge+="<span foreground='$color'>${levels[$level]}</span> "
  tooltip+="Cœur $((core + 1)) : ${usage}%\n"
  ((core++))
done

printf -v global_display '%3d' "$global_usage"
printf '{"text":"%s <span foreground=\x27%s\x27>%s%%</span>","tooltip":"%s","class":"cpu-%s"}\n' "$gauge" "$global_color" "$global_display" "$tooltip" "$state"
