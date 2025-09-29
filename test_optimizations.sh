#!/bin/bash

# Compiler optimization testing script
echo "=== Compiler Optimization Performance Testing ==="
echo

# Array of optimization levels to test
opt_levels=("-O0" "-O1" "-O2" "-O3" "-Os" "-Ofast")

# Clean up any existing binaries
rm -f test_* 2>/dev/null

echo "Compiling with different optimization levels..."
echo

# Compile with each optimization level
for opt in "${opt_levels[@]}"; do
    binary_name="test_${opt//-/}"  # Remove dash for filename
    echo "Compiling with $opt -> $binary_name"
    gcc $opt -march=native -o "$binary_name" test.c
    if [ $? -ne 0 ]; then
        echo "Error: Compilation failed with $opt"
        exit 1
    fi
done

echo
echo "=== Running Performance Tests ==="
echo

# Run each compiled version multiple times and average the results
runs=5
echo "Running each test $runs times and averaging results..."
echo

for opt in "${opt_levels[@]}"; do
    binary_name="test_${opt//-/}"
    echo "Testing optimization level: $opt"
    echo "----------------------------------------"
    
    total_time=0
    total_cycles=0
    
    for ((i=1; i<=runs; i++)); do
        echo "Run $i:"
        output=$(./"$binary_name")
        echo "$output"
        
        # Extract time and cycles from output
        time_val=$(echo "$output" | grep "Time taken:" | awk '{print $3}')
        cycles_val=$(echo "$output" | grep "CPU cycles:" | awk '{print $3}')
        
        total_time=$(echo "$total_time + $time_val" | bc -l)
        total_cycles=$(echo "$total_cycles + $cycles_val" | bc -l)
        echo
    done
    
    # Calculate averages
    avg_time=$(echo "scale=6; $total_time / $runs" | bc -l)
    avg_cycles=$(echo "scale=0; $total_cycles / $runs" | bc -l)
    
    echo "Average time: ${avg_time} seconds"
    echo "Average cycles: ${avg_cycles}"
    echo "=========================================="
    echo
done

echo "=== Assembly Code Analysis ==="
echo "Generating assembly code for each optimization level..."
echo

# Generate assembly code for analysis
for opt in "${opt_levels[@]}"; do
    asm_file="test_${opt//-/}.s"
    echo "Generating assembly for $opt -> $asm_file"
    gcc $opt -march=native -S -o "$asm_file" test.c
done

echo
echo "Assembly files generated. You can examine them to see how"
echo "the compiler optimizes the loop at different levels."
echo
echo "Key files to examine:"
echo "- test_O0.s  (no optimization)"
echo "- test_O2.s  (standard optimization)"
echo "- test_O3.s  (aggressive optimization)"
echo "- test_Ofast.s (fastest, may break standards compliance)"