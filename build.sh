#!/bin/bash

set -e

mkdir -p build

nasm -f elf32 boot/boot.asm -o build/boot.o

x86_64-elf-gcc -ffreestanding -m64 -c kernel/kernel64.c -o build/kernel.o

x86_64-elf-ld -T linker.ld -o build/kernel.bin build/boot.o build/kernel.o

echo "Built NeonForgeOS kernel"