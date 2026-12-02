#!/usr/bin/env bash

if [[ ${1:-} != "--menu" ]]; then
  printf '\n'
  exit 0
fi

choice=$(printf '%s\n' \
  'Suspend' \
  'Reboot' \
  'Power off' \
  | fuzzel --dmenu --prompt 'Power: ')

case "$choice" in
  Suspend)
    systemctl suspend
    ;;
  Reboot)
    systemctl reboot
    ;;
  'Power off')
    systemctl poweroff
    ;;
esac
