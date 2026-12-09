#!/bin/sh
# Minimal RAUC custom bootloader backend: state in files.
S=/var/lib/rauc/boot
mkdir -p $S
case "$1" in
  get-primary) cat $S/primary 2>/dev/null || echo A ;;
  set-primary) echo "$2" > $S/primary ;;
  get-state) cat $S/state-$2 2>/dev/null || echo good ;;
  set-state) echo "$3" > $S/state-$2 ;;
  get-current) cat $S/current 2>/dev/null || echo A ;;
esac
