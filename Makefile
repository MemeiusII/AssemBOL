SHELL := /bin/zsh

ASM_FILE ?= ../test.asm

all: clean build run test

clean:
	echo "Cleaning..."
	rm -rf build

build: main.cob
	echo "Building..."
	mkdir build
	cd build
	cobc -x main.cob -o build/asmbol
	cd ..

run: build/asmbol
	echo "Running..."
	cd build && ./asmbol $(ASM_FILE)

test: build/a.prg
	echo "Testing..."
	if diff -u <(xxd build/a.prg) <(xxd master.bin) >/dev/null; then \
		echo "Passed: binary matches expected output"; \
	else \
		echo "Failed: binary does not matche expected output"; \
	fi

.SILENT:
