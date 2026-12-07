import csv
import json
from pathlib import Path
from statistics import mean

CLOCK_HZ = 100_000_000

RESULTS = Path("results")

POLICIES = {
    0: "Fixed Priority",
    1: "EDF"
}

with open(RESULTS / "benchmark.csv") as file:
    rows = [
        {key: int(value) for key, value in row.items()}
        for row in csv.DictReader(file)
    ]

summary = {}

for mode, name in POLICIES.items():

    tasks = [
        row for row in rows
        if row["mode"] == mode
    ]

    if len(tasks) != 8:
        raise ValueError(f"Incomplete benchmark: {name}")

    waiting = [
        t["start"] - t["arrival"]
        for t in tasks
    ]

    execution = [
        t["finish"] - t["start"]
        for t in tasks
    ]

    turnaround = [
        t["finish"] - t["arrival"]
        for t in tasks
    ]

    latency = [
        t["scheduling_latency"]
        for t in tasks
    ]

    missed = sum(t["miss"] for t in tasks)

    makespan = (
        max(t["finish"] for t in tasks)
        - min(t["arrival"] for t in tasks)
    )

    throughput = (
        len(tasks) * CLOCK_HZ / makespan
    )

    for t in tasks:
        assert t["arrival"] <= t["start"] <= t["finish"]

        assert t["miss"] == int(
            t["finish"] > t["deadline"]
        ), f"Deadline mismatch: {t}"

    metrics = {
        "completed_tasks": len(tasks),
        "execution_order": [
            t["task_id"] for t in tasks
        ],
        "average_waiting_cycles": mean(waiting),
        "maximum_waiting_cycles": max(waiting),
        "average_execution_cycles": mean(execution),
        "average_turnaround_cycles": mean(turnaround),
        "average_scheduling_latency": mean(latency),
        "maximum_scheduling_latency": max(latency),
        "deadline_misses": missed,
        "deadline_miss_rate": missed / len(tasks) * 100,
        "makespan_cycles": makespan,
        "throughput_tasks_per_second": throughput
    }

    summary[name] = metrics

    print("\n" + "=" * 50)
    print(name.upper())
    print("=" * 50)

    for key, value in metrics.items():

        if isinstance(value, float):
            value = f"{value:.2f}"

        print(f"{key:36} : {value}")

with open(RESULTS / "performance_summary.json", "w") as file:
    json.dump(summary, file, indent=4)

print("\nPerformance analysis completed.")
