#!/bin/sh
exec sh "$(dirname -- "$0")/reproduce.sh" single \
  'internal state=6 (done) but busy=1'
