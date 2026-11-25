# make    builds linux.elf: Linux with busybox on BoomTop, console on RTT
#
# The kernel, the firmware and the way they are put together are
# run-heliodor's (linux/ there): the same kernel runs on every core. Build
# its kernel first (`make -C <run-heliodor>/linux`), and say where it is in
# local.mk (HELIODOR). The firmware is built for this core: it emulates the
# `time` CSR, which BOOM lacks, does the misaligned loads and stores BOOM
# traps on, and opens memory to S-mode through PMP. One ELF serves every
# config of the same clock: linux.elf the 50 MHz ones (boom.dts),
# linux-40mhz.elf the 40 MHz ones (boom-40mhz.dts).
-include local.mk
LINUX_CROSS ?= riscv64-unknown-linux-gnu-
HELIODOR    ?= ../run-heliodor
H := $(HELIODOR)/linux

# Where fw.S puts the device tree: in memory, past the kernel.
DTB_ADDR := 0x81e00000

.PHONY: all clean
all: linux.elf linux-40mhz.elf

linux.elf: build/boom.dtb
linux-40mhz.elf: build/boom-40mhz.dtb
build/boom-40mhz.dtb: boom.dts

# One hart; the kernel Image is H/build/Image (image.S takes it from there).
linux.elf linux-40mhz.elf: $(H)/fw.S $(H)/image.S $(H)/link.ld $(H)/build/Image
	$(LINUX_CROSS)gcc -march=rv64imac_zicsr_zifencei -mabi=lp64 -nostdlib -static \
		-DDTB_ADDR=$(DTB_ADDR) -Wl,--defsym=DTB_ADDR=$(DTB_ADDR) \
		-DDTB_FILE='"$(abspath $(filter %.dtb,$^))"' -DNHARTS=1 -DEMULATE_TIME -DEMULATE_MISALIGNED -DPMP \
		-Wa,-I$(H) -T $(H)/link.ld -o $@ $(H)/fw.S $(H)/image.S

build/%.dtb: %.dts
	mkdir -p build
	dtc -I dts -O dtb -o $@ $<

clean:
	rm -rf linux.elf linux-40mhz.elf build
