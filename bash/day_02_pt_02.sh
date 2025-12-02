#!/bin/bash
# This is almost the same code used for part 1. The difference is a single character.
cat "$1" \
  | tr ',-' $'\n ' \
  | xargs -n2 seq \
  | grep -E '^([[:digit:]]+)\1+$' \
  | awk '{total=total+$1} END{print "Sum of invalid IDs: " total}'
