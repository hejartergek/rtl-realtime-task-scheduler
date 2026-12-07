# Hardware-Based Real-Time Task Scheduler

A modular RTL implementation of a hardware-based
real-time task scheduler written in Verilog HDL.

The project explores hardware-assisted task scheduling,
deadline monitoring, deterministic control logic,
and scheduling policy comparison for embedded systems.

## Features

- Fixed Priority Scheduling
- Earliest Deadline First (EDF)
- Runtime scheduling policy selection
- Eight-entry hardware task register bank
- 32-bit system timer
- Non-preemptive task execution
- Waiting and active task deadline monitoring
- Ready-valid task submission interface
- Finite State Machine based control unit
- Self-checking Verilog testbenches
- Automated performance benchmarking
- Generic hardware synthesis using Yosys

## System Architecture

```mermaid
flowchart TD
    A[External Task Interface] --> B[Task Register Bank]
    B --> C[Priority Arbiter]
    B --> D[EDF Scheduler]
    B --> E[Deadline Monitor]
    C --> F[Policy Selector]
    D --> F
    F --> G[Scheduler FSM]
    H[System Timer] --> E
    H --> G
    G --> I[Task Execution Model]
    I -->|Done| G
    G -->|Remove Task| B
    G --> J[Completion Status]
    E --> K[Deadline Miss Status]


cat > .gitignore <<'EOF'
# Simulation binaries
results/*_sim
*.vvp
*.out

# Waveform files
*.vcd
*.fst

# Generated netlists
results/scheduler_flat.json
results/scheduler_netlist.json

# Python
__pycache__/
*.pyc
.venv/

# Editors
.vscode/
.idea/
*.swp

# Operating system
.DS_Store
Thumbs.db
