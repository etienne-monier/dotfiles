#!/usr/bin/env bash

set -u

active=$(niri msg keyboard-layouts 2>/dev/null | awk '$1 == "*" { $1 = ""; $2 = ""; sub(/^[[:space:]]+/, ""); print; exit }')

if [[ "$active" == *"Ergo"* ]]; then
  label=ERGOL
else
  label=FR
fi

printf '{"text":"%s","tooltip":"%s"}\n' "$label" "${active:-Unknown layout}"
