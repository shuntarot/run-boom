# make -C sim    boots ../linux.elf on a config's boom_top in Verilator (5.x)
#
# CONFIG=<dir> picks the config (v3-w2). ELF=<elf> boots another;
# CYCLES=<n> stops there; KEYS is typed at the first shell prompt (the
# default powers off, which ends the run); STAMP=1 starts each console line
# with the cycle.
-include ../local.mk
VERILATOR ?= verilator
CONFIG    ?= v3-w2
ELF       ?= ../linux.elf
CYCLES    ?= 0
KEYS      ?= cat /proc/cpuinfo; exit
STAMP     ?= 0
JOBS      ?= 8
C         := ../$(CONFIG)
OBJ       := obj_$(CONFIG)
AXI       := $(C)/dependencies/std/axi_if/axi_pkg.sv $(C)/dependencies/std/axi_if/axi_if.sv
SV        := $(C)/rtl/boom_top.sv
DUT       := run_boom_$(subst -,_,$(CONFIG))_boom_top

run: $(OBJ)/Vtb
	python3 -I elf2mem.py $(ELF) prog.mem > rtt.txt
	$(OBJ)/Vtb +cycles=$(CYCLES) +rtt=$$(cat rtt.txt) +stamp=$(STAMP) '+keys=$(KEYS)'

$(OBJ)/Vtb: tb.sv axi_mem.sv $(SV)
	$(VERILATOR) --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style \
		--build-jobs $(JOBS) --Mdir $(OBJ) +define+DUT=$(DUT) \
		+define+STOP_COND=tb.asserts_on +define+ASSERT_VERBOSE_COND=tb.asserts_on \
		--top-module tb tb.sv axi_mem.sv $(AXI) $(SV)

$(SV): ../rtl/boom_top.veryl $(C)/rtl/BoomTop.sv $(C)/Veryl.lock
	$(MAKE) -C $(C)
	cd $(C) && veryl build

clean:
	rm -rf obj_* prog.mem rtt.txt
