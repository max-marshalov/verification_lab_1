#!/bin/sh

set -u

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
work=$(mktemp -d /tmp/tablebuilder-regression.XXXXXX)
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work/build" "$root/build"
cp -R "$root/tb" "$root/rtl" "$root/scripts" "$root/Makefile" "$work/"
export VERILATOR="$root/.tools/sources/verilator-5.052/bin/verilator"
export UVM_HOME="$root/.tools/sources/uvm-core-2020.3.1"
python3 "$work/scripts/regression.py"
status=$?
if [ -d "$work/build/regression" ]; then
  mkdir -p "$root/build/regression"
  rm -f "$root/build/regression/coverage-merge.log"
  cp -R "$work/build/regression/." "$root/build/regression/"
fi
printf 'Results: %s/build/regression\n' "$root"
exit "$status"
