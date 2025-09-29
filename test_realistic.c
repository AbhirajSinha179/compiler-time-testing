#define _POSIX_C_SOURCE 199309L
#include <stdio.h>
#include <time.h>
#include <stdint.h>
#include <stdlib.h>

// Function to read CPU cycles (x86_64)
static inline uint64_t rdtsc(void)
{
    uint32_t lo, hi;
    __asm__ __volatile__("rdtsc" : "=a"(lo), "=d"(hi));
    return ((uint64_t)hi << 32) | lo;
}

// Prevent compiler from optimizing away by making it volatile
volatile int global_result = 0;

int main(int argc, char **argv)
{
    int n = 1 << 20; // ~1 million iterations
 
    // Use argc to prevent complete optimization
    int multiplier = (argc > 1) ? atoi(argv[1]) : 5;

    // Timing variables
    struct timespec start_time, end_time;
    uint64_t start_cycles, end_cycles;

    printf("Testing loop with %d iterations, multiplier: %d\n", n, multiplier);

    // Start timing
    clock_gettime(CLOCK_MONOTONIC, &start_time);
    start_cycles = rdtsc();

    // The actual computation - harder to optimize away
    int j = 0;
    for (int i = 0; i < n; i++)
    {
        j += multiplier;
        // Add some work that's harder to optimize
        if (i % 1000 == 0)
        {
            global_result = j; // Force memory write
        }
    }

    // End timing
    end_cycles = rdtsc();
    clock_gettime(CLOCK_MONOTONIC, &end_time);

    // Calculate time difference
    double time_taken = (end_time.tv_sec - start_time.tv_sec) +
                        (end_time.tv_nsec - start_time.tv_nsec) / 1e9;

    printf("Result: %d\n", j);
    printf("Time taken: %.6f seconds\n", time_taken);
    printf("CPU cycles: %lu\n", end_cycles - start_cycles);
    printf("Cycles per iteration: %.6f\n", (double)(end_cycles - start_cycles) / n);

    return 0;
}