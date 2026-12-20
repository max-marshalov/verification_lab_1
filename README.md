# Задание 1: TableBuilder

Инструкция: [docs/huffman/assignment-1.md](docs/huffman/assignment-1.md).

Бесплатный UVM-маршрут: Verilator 5.052 + Accellera UVM 2020.3.1.
После установки пакетов ОС из инструкции выполните:

```sh
make bootstrap  # один раз: локальная установка открытых инструментов
make smoke      # обычный RTL smoke, DUT выбирается автоматически
make uvm        # UVM-проверка, seed по умолчанию 506989
```

Лицензия коммерческого симулятора не требуется. Исходный `uvm_tb.sv` сохранён
как стартовый каркас; разработанное окружение находится в `tb/`. Выбрать отдельный
сценарий: `make uvm CASE=equal`.

Полная регрессия: `make regression`. В WSL для более быстрой сборки
на Linux-диске используйте `sh scripts/regression_runner.sh`. Seed по умолчанию,
дополнительные seed случайных сценариев и число потоков заданы в `scripts/regression.py`. Логи,
waveform и сводка покрытия сохраняются в `build/regression/`. Ненулевой код
завершения означает обнаруженные ошибки либо проблему запуска; см. `summary.json`.
Результаты и ограничения проверки описаны в [reports/README.md](reports/README.md).
