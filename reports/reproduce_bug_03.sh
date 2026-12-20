#!/bin/sh
exec sh "$(dirname -- "$0")/reproduce.sh" equal \
  'table=decode index=256 addr=0x800 expected=0x0000000000610062 actual=0x0000000000620061'
