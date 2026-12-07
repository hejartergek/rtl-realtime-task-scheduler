.RECIPEPREFIX := >

IVERILOG = iverilog
VVP = vvp
YOSYS = yosys

RTL = $(wildcard rtl/*.v)

TESTS = system_timer \
        task_register_bank \
        priority_arbiter \
        edf_scheduler \
        scheduling_policy_selector \
        deadline_monitor \
        scheduler_fsm \
        task_execution_model \
        scheduler_top

.PHONY: all test benchmark synth clean help

all: test benchmark

test:
> @mkdir -p results
> @set -e; for test in $(TESTS); do \
    echo "Testing $$test..."; \
    $(IVERILOG) -g2012 \
        -s $${test}_tb \
        -o results/$${test}_sim \
        $(RTL) tb/$${test}_tb.v; \
    $(VVP) results/$${test}_sim; \
done
> @echo "ALL RTL TESTS PASSED"

benchmark:
> bash scripts/run_benchmark.sh

synth:
> @mkdir -p results
> $(YOSYS) -p "read_verilog $(RTL); hierarchy -check -top scheduler_top; synth -top scheduler_top -flatten; stat; check -assert; write_json results/scheduler_flat.json" > results/flat_synthesis.txt
> python3 scripts/analyze_resources.py

clean:
> rm -f results/*_sim
> rm -f results/*.vcd
> rm -f results/scheduler_flat.json
> rm -f results/scheduler_netlist.json

help:
> @echo "make test       Run RTL testbenches"
> @echo "make benchmark  Run performance analysis"
> @echo "make synth      Run hardware synthesis"
> @echo "make all        Run tests and benchmarks"
> @echo "make clean      Remove temporary files"
