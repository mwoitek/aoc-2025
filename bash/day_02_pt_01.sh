#!/bin/bash
# This is not the best solution, but I wanted to see if this problem could be
# solved using only Unix standard utilities.
cat "$1" \
  | tr ',-' $'\n ' \
  | xargs -n2 seq \
  | grep -E '^([[:digit:]]+)\1$' \
  | awk '{total=total+$1} END{print "Sum of invalid IDs: " total}'
