# Makefile for compiler optimization testing

CC = gcc
CFLAGS_BASE = -Wall -Wextra
SRC = test.c
SRC_REALISTIC = test_realistic.c

# Optimization levels
OPT_LEVELS = O0 O1 O2 O3 Os Ofast

# Generate target names
TARGETS = $(addprefix test_, $(OPT_LEVELS))
REALISTIC_TARGETS = $(addprefix realistic_, $(OPT_LEVELS))

.PHONY: all clean test realistic assembly summary help

all: $(TARGETS) $(REALISTIC_TARGETS)

# Simple test targets
test_O0: $(SRC)
	$(CC) $(CFLAGS_BASE) -O0 -o $@ $<

test_O1: $(SRC)
	$(CC) $(CFLAGS_BASE) -O1 -o $@ $<

test_O2: $(SRC)
	$(CC) $(CFLAGS_BASE) -O2 -o $@ $<

test_O3: $(SRC)
	$(CC) $(CFLAGS_BASE) -O3 -o $@ $<

test_Os: $(SRC)
	$(CC) $(CFLAGS_BASE) -Os -o $@ $<

test_Ofast: $(SRC)
	$(CC) $(CFLAGS_BASE) -Ofast -o $@ $<

# Realistic test targets
realistic_O0: $(SRC_REALISTIC)
	$(CC) $(CFLAGS_BASE) -O0 -o $@ $<

realistic_O1: $(SRC_REALISTIC)
	$(CC) $(CFLAGS_BASE) -O1 -o $@ $<

realistic_O2: $(SRC_REALISTIC)
	$(CC) $(CFLAGS_BASE) -O2 -o $@ $<

realistic_O3: $(SRC_REALISTIC)
	$(CC) $(CFLAGS_BASE) -O3 -o $@ $<

realistic_Os: $(SRC_REALISTIC)
	$(CC) $(CFLAGS_BASE) -Os -o $@ $<

realistic_Ofast: $(SRC_REALISTIC)
	$(CC) $(CFLAGS_BASE) -Ofast -o $@ $<

# Generate assembly files
assembly: 
	@echo "Generating assembly files..."
	$(CC) $(CFLAGS_BASE) -O0 -S -o test_O0.s $(SRC)
	$(CC) $(CFLAGS_BASE) -O2 -S -o test_O2.s $(SRC)
	$(CC) $(CFLAGS_BASE) -O3 -S -o test_O3.s $(SRC)
	$(CC) $(CFLAGS_BASE) -O0 -S -o realistic_O0.s $(SRC_REALISTIC)
	$(CC) $(CFLAGS_BASE) -O2 -S -o realistic_O2.s $(SRC_REALISTIC)
	$(CC) $(CFLAGS_BASE) -O3 -S -o realistic_O3.s $(SRC_REALISTIC)
	@echo "Assembly files generated!"

# Run quick tests
test: test_O0 test_O2 test_O3
	@echo "=== Quick Performance Comparison ==="
	@echo "Running simple loop test..."
	@echo "O0 (no optimization):"
	@./test_O0
	@echo
	@echo "O2 (standard optimization):"
	@./test_O2
	@echo
	@echo "O3 (aggressive optimization):"
	@./test_O3

# Run realistic tests
realistic: realistic_O0 realistic_O2 realistic_O3
	@echo "=== Realistic Performance Comparison ==="
	@echo "O0 (no optimization):"
	@./realistic_O0
	@echo
	@echo "O2 (standard optimization):"
	@./realistic_O2
	@echo
	@echo "O3 (aggressive optimization):"
	@./realistic_O3

# Run comprehensive summary
summary: all
	@./summary_report.sh

# Clean up generated files
clean:
	rm -f test_* realistic_* *.s

help:
	@echo "Available targets:"
	@echo "  all        - Build all test variants"
	@echo "  test       - Quick test with O0, O2, O3"
	@echo "  realistic  - Realistic test with O0, O2, O3"
	@echo "  assembly   - Generate assembly files for analysis"
	@echo "  summary    - Run comprehensive performance report"
	@echo "  clean      - Remove all generated files"
	@echo "  help       - Show this help message"