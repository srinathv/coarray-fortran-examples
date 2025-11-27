# Coarray Fortran Examples

This repository contains Coarray Fortran examples demonstrating parallel programming patterns using Fortran's native coarray features for PGAS (Partitioned Global Address Space) programming.

## What are Coarrays?

Coarrays are a native parallel programming feature in Fortran (introduced in Fortran 2008) that enables Single Program Multiple Data (SPMD) parallel programming. Each running instance is called an "image" and can access data on other images using intuitive array-like syntax.

## Repository Contents

- `simple_coarray_edge_case.f90` - Comprehensive example demonstrating:
  - Asymmetric local allocation patterns
  - Circular communication between images
  - Critical sections for thread-safe operations
  - Remote coarray access (reading from neighboring images)
  - Collective operations (`co_sum`, `co_max`)

## Installing GCC with Coarray Support on macOS

### Option 1: Using Homebrew (Recommended)

1. Install Homebrew if you don't have it:
```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

2. Install GCC (includes gfortran with coarray support):
```bash
brew install gcc
```

3. Verify installation:
```bash
gfortran --version
```

The Homebrew GCC installation includes OpenCoarrays support built-in.

### Option 2: Install OpenCoarrays Separately

If you need a more recent version or specific configuration:

```bash
brew install open-mpi
brew install opencoarrays
```

### Verify Coarray Support

Check if your gfortran supports coarrays:
```bash
gfortran -v 2>&1 | grep -i coarray
```

Or try compiling a simple coarray program:
```bash
echo 'program test; integer :: x[*]; print *, this_image(); end program' > test.f90
caf test.f90 -o test
```

## Compilation Instructions

### Basic Compilation

For single-image execution (no parallelism, mainly for syntax checking):
```bash
gfortran -fcoarray=single simple_coarray_edge_case.f90 -o simple_coarray
./simple_coarray
```

### Parallel Compilation with OpenCoarrays

For multi-image parallel execution:

1. Using the Coarray Fortran wrapper (caf):
```bash
caf simple_coarray_edge_case.f90 -o simple_coarray
cafrun -n 4 ./simple_coarray
```

2. Using gfortran directly:
```bash
gfortran -fcoarray=lib simple_coarray_edge_case.f90 -o simple_coarray -lcaf_mpi
mpirun -n 4 ./simple_coarray
```

### Compilation Script

A helper script `compile.sh` is provided for convenience:
```bash
chmod +x compile.sh
./compile.sh
```

## Running the Examples

### Run with different number of images:

```bash
# Run with 2 images
cafrun -n 2 ./simple_coarray

# Run with 4 images
cafrun -n 4 ./simple_coarray

# Run with 8 images
cafrun -n 8 ./simple_coarray
```

### Expected Output

The program will display:
- Allocation patterns for each image
- Circular communication patterns
- Remote data access from neighboring images
- Results of collective operations (co_sum, co_max)

## Key Coarray Concepts Demonstrated

1. **Image Identification**: `this_image()` and `num_images()`
2. **Coarray Syntax**: `variable[image_index]` for remote access
3. **Synchronization**: `sync all` for barrier synchronization
4. **Critical Sections**: `critical` blocks for mutual exclusion
5. **Collective Operations**: `co_sum()`, `co_max()`

## Troubleshooting

### "cafrun: command not found"

If `cafrun` is not found, you may need to add it to your PATH or use MPI directly:
```bash
export PATH="/usr/local/bin:$PATH"
```

Or use mpirun instead:
```bash
mpirun -n 4 ./simple_coarray
```

### Compilation Errors

If you get coarray-related compilation errors:
1. Ensure GCC version is 5.1 or higher: `gfortran --version`
2. Check if OpenCoarrays is installed: `brew list | grep opencoarrays`
3. Try reinstalling: `brew reinstall gcc opencoarrays`

### Runtime Errors

If the program crashes at runtime:
- Ensure the number of images is reasonable (2-8 for testing)
- Check that MPI is properly configured
- Try running with `-fcoarray=single` first to verify logic

## Learning Resources

- [Fortran Coarray Documentation](https://gcc.gnu.org/onlinedocs/gfortran/Coarrays.html)
- [OpenCoarrays Project](http://www.opencoarrays.org/)
- [Fortran 2018 Standard](https://j3-fortran.org/doc/year/18/18-007r1.pdf)

## License

MIT License - Feel free to use and modify these examples for learning purposes.

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests with:
- Additional coarray examples
- Performance improvements
- Bug fixes
- Documentation enhancements
