#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"

scenario=$1
expected=$2
status=0
python3 scripts/run_uvm.py --case "$scenario" --seed 506989 --jobs 3 || status=$?

case "$status" in
  0|1) ;;
  *)
    printf '%s\n' 'Симуляция не завершилась. Проверьте build/uvm/compile.log и build/uvm/run.log.' >&2
    exit 2
    ;;
esac

if [ "$status" -eq 1 ] && grep -F -- "$expected" build/uvm/run.log; then
  exit 0
fi

printf '%s\n' "Сценарий $scenario не воспроизвёл ожидаемое расхождение." >&2
exit 1
