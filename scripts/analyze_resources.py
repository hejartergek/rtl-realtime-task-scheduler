import json
from collections import Counter
from pathlib import Path

results = Path("results")

with open(results / "scheduler_flat.json") as file:
    netlist = json.load(file)

module = netlist["modules"]["scheduler_top"]

cells = module["cells"]

counts = Counter(
    cell["type"]
    for cell in cells.values()
)

print("=" * 45)
print("HARDWARE RESOURCE UTILIZATION")
print("=" * 45)

print(f"Total cells: {len(cells)}")

for name, count in counts.most_common():
    print(f"{name:25} {count:6}")

summary = {
    "total_cells": len(cells),
    "cell_types": dict(counts)
}

with open(results / "resource_summary.json", "w") as file:
    json.dump(summary, file, indent=4)
