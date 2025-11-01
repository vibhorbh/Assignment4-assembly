#!/bin/bash

# Program name: Sum of Values Build Script
# Author: Vibhor Bhargava
# Email: vibhor.b@csu.fullerton.edu
# CWID: 885160317
# Class: 240-13 Section 13

# This script assembles, links, and runs the Sum of Values assignment.

echo "--- Assembling modules ---"

nasm -f elf64 -o arithmetic.o arithmetic.asm -l arithmetic.lis
nasm -f elf64 -o adder.o adder.asm -l adder.lis
nasm -f elf64 -o getnumbers.o getnumbers.asm -l getnumbers.lis
nasm -f elf64 -o outputarray.o outputarray.asm -l outputarray.lis
nasm -f elf64 -o ftoa.o ftoa.asm -l ftoa.lis
nasm -f elf64 -o getline.o getline.asm -l getline.lis
nasm -f elf64 -o getchar.o getchar.asm -l getchar.lis
nasm -f elf64 -o atof.o atof.asm -l atof.lis
nasm -f elf64 -o isfloat.o isfloat.asm -l isfloat.lis

echo "--- Linking executable ---"
ld -o sum_app arithmetic.o adder.o getnumbers.o outputarray.o ftoa.o getline.o getchar.o atof.o isfloat.o

echo "--- Build complete. Running program... ---"
echo ""
./sum_app