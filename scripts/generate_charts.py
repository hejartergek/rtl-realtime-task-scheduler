import json
from pathlib import Path

results = Path("results")

with open(results / "performance_summary.json") as file:
    data = json.load(file)

metrics = [
    ("Average waiting", "average_waiting_cycles", "cycles"),
    ("Average turnaround", "average_turnaround_cycles", "cycles"),
    ("Scheduling latency", "average_scheduling_latency", "cycles"),
    ("Deadline miss rate", "deadline_miss_rate", "%")
]

svg = [
    '<svg xmlns="http://www.w3.org/2000/svg" '
    'width="900" height="650" viewBox="0 0 900 650">',
    '<rect width="900" height="650" fill="#0f172a"/>',
    '<g font-family="Arial" fill="#e2e8f0">',
    '<text x="40" y="45" font-size="25" font-weight="bold">'
    'RTL Scheduler Performance</text>',
    '<text x="40" y="75" font-size="14">'
    'Fixed Priority vs Earliest Deadline First</text>'
]

for i, (label, key, unit) in enumerate(metrics):

    y = 120 + i * 125

    fp = data["Fixed Priority"][key]
    edf = data["EDF"][key]

    scale = max(fp, edf, 1)

    svg.append(
        f'<text x="40" y="{y}" font-size="17">'
        f'{label} ({unit})</text>'
    )

    for j, (name, value, color) in enumerate([
        ("FP", fp, "#3b82f6"),
        ("EDF", edf, "#22c55e")
    ]):

        by = y + 15 + j * 35
        width = value / scale * 580

        svg.append(
            f'<text x="40" y="{by+18}" '
            f'font-size="14">{name}</text>'
        )

        svg.append(
            f'<rect x="100" y="{by}" '
            f'width="{width}" height="24" '
            f'rx="4" fill="{color}"/>'
        )

        svg.append(
            f'<text x="{110+width}" y="{by+18}" '
            f'font-size="14">{value:.2f}</text>'
        )

svg.append('</g></svg>')

output = results / "performance_comparison.svg"

output.write_text("\n".join(svg))

print(f"Chart generated: {output}")
