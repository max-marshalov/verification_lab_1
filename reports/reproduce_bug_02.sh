#!/bin/sh
exec sh "$(dirname -- "$0")/reproduce.sh" single \
  'table=encode index=98 addr=0x310 expected=0x0000000000000000 actual=0x0000000000000001'
