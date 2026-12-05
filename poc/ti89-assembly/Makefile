CROSS ?= m68k-linux-gnu-
PYTHON ?= python3
AS68 = $(CROSS)as
LD68 = $(CROSS)ld
OBJCOPY68 = $(CROSS)objcopy

.PHONY: all
all: NEOFIGHT.89z

build/.art: art.py effects.py
	$(PYTHON) art.py
	$(PYTHON) effects.py
	touch $@

build/neofight.o: neofight.s moves.s build/.art
	$(AS68) -m68000 -o $@ $<

build/gray.o: vendor/gray.s
	mkdir -p build
	$(AS68) -m68000 -o $@ $<

build/neofight.elf: build/neofight.o build/gray.o
	$(LD68) -Ttext=0 -e _start -o $@ $^

build/neofight.bin: build/neofight.elf
	$(OBJCOPY68) -O binary -j .text $< $@

NEOFIGHT.89z: build/neofight.bin make_89z.py
	$(PYTHON) make_89z.py $< $@
