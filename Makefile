# An RTL assignment contains one DUT; keep an explicit MODULE override available.
.DEFAULT_GOAL := smoke
MODULE ?= $(if $(wildcard rtl/Codec.sv),Codec,TableBuilder)
LOCAL_VERILATOR := $(CURDIR)/.tools/sources/verilator-5.052/bin/verilator
VERILATOR ?= $(if $(wildcard $(LOCAL_VERILATOR)_bin),$(LOCAL_VERILATOR),verilator)
PYTHON ?= python3
JOBS ?= 2
SEED ?= 506989
UVM_TEST ?= lab_test
CASE ?= example
UVM_FILES ?= rtl/$(MODULE).sv tb/table_if.sv tb/uvm_tb.sv
.PHONY: bootstrap smoke uvm regression clean
bootstrap:
	$(PYTHON) scripts/bootstrap.py --jobs $(JOBS)
smoke:
	mkdir -p build/smoke
	$(VERILATOR) --binary --timing --trace -Wno-fatal --top-module smoke --Mdir build/smoke rtl/$(MODULE).sv smoke.sv
	./build/smoke/Vsmoke
# Compile the official Accellera UVM library with the local free toolchain.
uvm:
	$(PYTHON) scripts/run_uvm.py --test $(UVM_TEST) --seed $(SEED) --case $(CASE) --jobs $(JOBS) --sources $(UVM_FILES)
regression:
	$(PYTHON) scripts/regression.py
clean:
	rm -rf build work transcript vsim.wlf *.vcd
