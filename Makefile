ASM_FILE ?= ../test.asm

all: clean build run

build: main.cob
	echo "===Build Stare==="
	mkdir build
	cobc -x main.cob -o build/asmbol
	echo "===Build Finished==="

clean:
	rm -rf build && clear

run: build/asmbol
	cd build && ./asmbol $(ASM_FILE)
