#!/bin/bash

# Coarray Fortran Compilation Script
# This script compiles the coarray examples with appropriate flags

set -e  # Exit on error

PROGRAM="simple_coarray_edge_case"
SOURCE="${PROGRAM}.f90"
OUTPUT="${PROGRAM}"

echo "=========================================="
echo "Coarray Fortran Compilation Script"
echo "=========================================="
echo ""

# Check if source file exists
if [ ! -f "$SOURCE" ]; then
    echo "ERROR: Source file $SOURCE not found!"
    exit 1
fi

# Check if gfortran is available
if ! command -v gfortran &> /dev/null; then
    echo "ERROR: gfortran not found!"
    echo "Please install GCC with: brew install gcc"
    exit 1
fi

echo "Fortran compiler found: $(gfortran --version | head -n 1)"
echo ""

# Determine compilation mode
MODE="${1:-lib}"

case $MODE in
    single)
        echo "Compiling with -fcoarray=single (single image mode)..."
        gfortran -fcoarray=single "$SOURCE" -o "$OUTPUT"
        echo "Compilation successful!"
        echo ""
        echo "Run with: ./$OUTPUT"
        ;;
    
    lib)
        echo "Compiling with -fcoarray=lib (multi-image mode)..."
        if gfortran -fcoarray=lib "$SOURCE" -o "$OUTPUT" -lcaf_mpi 2>/dev/null; then
            echo "Compilation successful!"
            echo ""
            echo "Run with: cafrun -n 4 ./$OUTPUT"
            echo "Or with: mpirun -n 4 ./$OUTPUT"
        else
            echo "WARNING: -fcoarray=lib failed. Trying with caf wrapper..."
            if command -v caf &> /dev/null; then
                caf "$SOURCE" -o "$OUTPUT"
                echo "Compilation successful with caf!"
                echo ""
                echo "Run with: cafrun -n 4 ./$OUTPUT"
            else
                echo "ERROR: Neither -fcoarray=lib nor caf wrapper available."
                echo "Falling back to single-image mode..."
                gfortran -fcoarray=single "$SOURCE" -o "$OUTPUT"
                echo "Compiled in single-image mode."
                echo "Run with: ./$OUTPUT"
            fi
        fi
        ;;
    
    *)
        echo "ERROR: Unknown mode '$MODE'"
        echo "Usage: $0 [single|lib]"
        echo "  single - Compile for single image (no parallelism)"
        echo "  lib    - Compile for multi-image with MPI (default)"
        exit 1
        ;;
esac

echo ""
echo "=========================================="
echo "Build complete!"
echo "=========================================="
