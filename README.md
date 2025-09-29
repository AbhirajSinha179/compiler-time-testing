# Compiler Optimization Testing

This project demonstrates the dramatic impact of compiler optimizations on program performance through practical examples and timing measurements.

## Files Overview

-   `test.c` - Simple loop test that can be completely optimized away
-   `test_realistic.c` - More realistic test with side effects to prevent complete optimization
-   `Makefile` - Build system for easy compilation and testing
-   `summary_report.sh` - Comprehensive performance analysis script
-   Various generated binaries and assembly files

## Key Findings

### Test 1: Simple Loop (Complete Optimization)

```c
for (int i = 0; i < n; i++) {
    j += 5;
}
```

**Results:**

-   **-O0**: ~4000 CPU cycles (actual loop execution)
-   **-O2/-O3**: ~15 CPU cycles (loop completely eliminated!)

The compiler recognizes this loop only calculates `n × 5` and replaces the entire loop with a single instruction loading the final result.

### Test 2: Realistic Loop (Partial Optimization)

```c
for (int i = 0; i < n; i++) {
    j += multiplier;
    if (i % 1000 == 0) {
        global_result = j; // Prevents complete optimization
    }
}
```

**Results:**

-   **-O0**: ~5.4M CPU cycles
-   **-O2**: ~3.6M CPU cycles (1.5x faster)
-   **-O3**: ~3.0M CPU cycles (1.8x faster)

## Usage

### Quick Start

```bash
# Build and run basic comparison
make test

# Build and run realistic comparison
make realistic

# Generate comprehensive report
make summary

# Generate assembly files for analysis
make assembly
```

### Manual Compilation

```bash
# Compile with different optimization levels
gcc -O0 -o test_O0 test.c
gcc -O2 -o test_O2 test.c
gcc -O3 -o test_O3 test.c

# Run tests
./test_O0
./test_O2
./test_O3
```

## Optimization Techniques Demonstrated

1. **Constant Folding**: Computing constant expressions at compile time
2. **Dead Code Elimination**: Removing computations with no observable effects
3. **Loop Optimization**: Unrolling, strength reduction, vectorization
4. **Register Allocation**: Keeping frequently used variables in CPU registers
5. **Instruction Scheduling**: Reordering instructions for better pipeline utilization

## Assembly Analysis

The generated assembly files show exactly how the compiler transforms your code:

-   `test_O0.s` - Unoptimized: Contains actual loop with jumps and comparisons
-   `test_O2.s` - Optimized: Loop replaced with `movl $5242880, %edx`
-   `test_O3.s` - Aggressively optimized: Similar to O2 for this simple case

## Timing Methodology

The code uses two timing approaches:

1. **High-resolution wall-clock time** via `clock_gettime(CLOCK_MONOTONIC)`
2. **CPU cycle counting** via `rdtsc` instruction

This provides both human-readable time measurements and precise cycle counts for detailed performance analysis.

## Key Lessons

1. **Always use optimization flags in production** (`-O2` is standard, `-O3` for performance-critical code)
2. **Modern compilers are incredibly sophisticated** - they can eliminate entire computations
3. **Profile before optimizing** - the compiler may have already solved your performance problem
4. **Side effects matter** - volatile variables and I/O prevent aggressive optimization
5. **Measurement is crucial** - actual performance can differ dramatically from expectations

## Extending the Tests

To test other optimization scenarios, modify `test_realistic.c`:

```c
// Test different patterns:
// - Array access patterns
// - Function calls
// - Conditional branches
// - Mathematical operations
// - Memory allocation patterns
```

The framework provides timing infrastructure to measure any code pattern you want to test.

## Requirements

-   GCC compiler
-   Linux/Unix system with x86_64 architecture (for `rdtsc` instruction)
-   `make` utility (optional, for convenient building)
