#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

mkdir -p results

echo "[1/5] Compiling RTL..."

iverilog -g2012 \
    -s scheduler_benchmark_tb \
    -o results/benchmark_sim \
    rtl/*.v \
    tb/scheduler_benchmark_tb.v

echo "[2/5] Running benchmark..."

vvp results/benchmark_sim \
    | tee results/benchmark_log.txt

echo "[3/5] Analyzing performance..."

python3 scripts/analyze_performance.py \
    | tee results/performance_report.txt

python3 scripts/generate_charts.py

echo "[4/5] Synthesizing hardware..."

yosys -p "read_verilog rtl/*.v; hierarchy -check -top scheduler_top; synth -top scheduler_top -flatten; stat; check -assert; write_json results/scheduler_flat.json" \
    > results/flat_synthesis.txt

echo "[5/5] Analyzing resources..."

python3 scripts/analyze_resources.py \
    | tee results/resource_report.txt

echo "ALL BENCHMARK STEPS COMPLETED"
