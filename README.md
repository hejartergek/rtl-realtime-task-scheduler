# Hardware-Based Real-Time Task Scheduler

A modular RTL implementation of a hardware-based real-time task scheduler written in Verilog HDL.

The project explores hardware-assisted task scheduling, deadline monitoring, deterministic control logic, and scheduling policy comparison for embedded systems.

## Features

- Fixed Priority Scheduling
- Earliest Deadline First (EDF)
- Runtime scheduling policy selection
- Eight-entry hardware task register bank
- 32-bit system timer
- Non-preemptive task execution
- Waiting and active task deadline monitoring
- Ready-valid task submission interface
- Finite State Machine (FSM) based control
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
```

## Hardware Specifications

| Parameter | Value |
|---|---|
| HDL | Verilog |
| Waiting Task Capacity | 8 |
| Task ID Width | 8 bits |
| Priority Width | 3 bits |
| Deadline Width | 32 bits |
| Execution Duration Width | 16 bits |
| Task Storage | 480 bits |
| System Timer | 32 bits |
| Simulation Clock | 100 MHz |
| Execution Model | Non-preemptive |
| Scheduling Policies | Fixed Priority, EDF |

## RTL Modules

| Module | Description |
|---|---|
| system_timer | System cycle counter |
| task_register_bank | Hardware task storage |
| priority_arbiter | Priority-based task selection |
| edf_scheduler | Deadline-based task selection |
| scheduling_policy_selector | Runtime policy selection |
| deadline_monitor | Deadline violation detection |
| scheduler_fsm | Scheduling control unit |
| task_execution_model | Cycle-based execution model |
| scheduler_top | Top-level system integration |

## Scheduling Policies

### Fixed Priority Scheduling

Selects the valid task with the highest priority value.

### Earliest Deadline First (EDF)

Selects the valid task with the earliest absolute deadline.

Both policies resolve equal values using the lowest valid slot index.

## Scheduler State Machine

```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> SELECT: Task available
    SELECT --> IDLE: No valid task
    SELECT --> DISPATCH: Task selected
    DISPATCH --> RUNNING
    RUNNING --> COMPLETE: Execution done
    COMPLETE --> IDLE
```

## Repository Structure

```text
rtl-realtime-task-scheduler/
├── rtl/
├── tb/
├── scripts/
├── results/
├── docs/
├── .github/workflows/
├── Makefile
├── .gitignore
└── README.md
```

## Development Tools

- Verilog HDL
- Icarus Verilog
- Yosys
- Python 3
- GNU Make
- Git and GitHub Actions
- GTKWave (optional)

## Getting Started

Clone the repository:

```bash
git clone https://github.com/hejartergek/rtl-realtime-task-scheduler.git
cd rtl-realtime-task-scheduler
```

Run RTL verification:

```bash
make test
```

Run performance benchmarks:

```bash
make benchmark
```

Run hardware synthesis:

```bash
make synth
```

Run the complete verification workflow:

```bash
make all
```

## Performance Analysis

The benchmark compares Fixed Priority and EDF scheduling using an identical eight-task workload.

The performance analysis includes:

- Scheduling latency
- Average and maximum waiting time
- Execution time
- Turnaround time
- Deadline miss rate
- Throughput
- Generic logic cell utilization

Benchmark reports and synthesis results are generated in the results directory.

## Verification Strategy

The verification suite is designed to cover:

- Timer counting and reset behavior
- Task insertion and removal
- Register bank capacity
- Priority-based arbitration
- Deadline-based arbitration
- Runtime policy switching
- Deadline violation detection
- FSM transitions
- Non-preemptive execution
- End-to-end system integration

## Design Limitations

- Task execution is modeled using a cycle counter.
- The system does not execute processor instructions.
- Scheduling is non-preemptive.
- Timer rollover is not supported.
- Equal-priority arbitration is not FIFO-based.
- The 100 MHz clock is a simulation assumption.
- Physical FPGA implementation and timing closure have not been performed.

## Future Improvements

- Preemptive scheduling
- Round-robin arbitration
- Configurable task capacity
- Timer rollover support
- Hardware interrupt generation
- AXI-Lite interface
- RISC-V processor integration
- Physical FPGA implementation
- Static timing analysis

## Author

**Hejar Tergek**

Computer Engineering

Embedded Systems | RTL Design | Computer Architecture | Real-Time Systems

