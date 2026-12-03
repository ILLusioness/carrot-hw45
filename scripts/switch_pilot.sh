#!/usr/bin/env bash
# Point /data/openpilot at the other installed tree and reboot.
# Settings stay separate: sunnypilot uses /data/params, carrot uses /data/params_carrot.
set -euo pipefail

target="${1:-}"
case "$target" in
  sunnypilot|carrot) ;;
  *)
    echo "usage: switch_pilot.sh sunnypilot|carrot" >&2
    exit 2
    ;;
esac

dest="/data/openpilot.${target}"
if [ ! -d "$dest" ]; then
  echo "missing ${dest}" >&2
  exit 1
fi

# A first switch from a normal directory install parks that tree under its own name.
if [ -d /data/openpilot ] && [ ! -L /data/openpilot ]; then
  other="sunnypilot"
  if [ "$target" = "sunnypilot" ]; then
    other="carrot"
  fi
  park="/data/openpilot.${other}"
  if [ -e "$park" ]; then
    echo "refusing to move live /data/openpilot over ${park}" >&2
    exit 1
  fi
  mv /data/openpilot "$park"
fi

ln -sfn "$dest" /data/openpilot
sync
reboot
