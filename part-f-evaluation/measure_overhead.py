
import csv
import os
import platform
import statistics
import subprocess
import sys
import time

if len(sys.argv) != 2:
    sys.exit("Usage: python3 measure_overhead.py baseline|protected")

condition = sys.argv[1]

if condition not in ("baseline", "protected"):
    sys.exit("Invalid condition")

if os.getuid() == 0:
    sys.exit("Run as a normal user")

command = ["/usr/bin/true"]
warmup = 100
repetitions = 1000
batches = 10

os.makedirs("results", exist_ok=True)

print("Hostname:", platform.node())
print("Kernel:", platform.release())
print("Architecture:", platform.machine())
print("UID:", os.getuid())
print("Condition:", condition)
print("Command:", command)
print("Executions per batch:", repetitions)

for _ in range(warmup):
    subprocess.run(command, check=True)

samples = []

for batch in range(batches):
    start = time.perf_counter_ns()

    for _ in range(repetitions):
        subprocess.run(command, check=True)

    elapsed = time.perf_counter_ns() - start
    average_us = elapsed / repetitions / 1000
    samples.append(average_us)

    print(f"Batch {batch + 1}: {average_us:.3f} us/exec")

filename = f"results/D-{condition}-overhead.csv"

with open(filename, "w", newline="") as output:
    writer = csv.writer(output)
    writer.writerow(["batch", "microseconds_per_execution"])

    for index, sample in enumerate(samples, 1):
        writer.writerow([index, sample])

print(f"Mean: {statistics.mean(samples):.3f} us/exec")
print(f"Median: {statistics.median(samples):.3f} us/exec")
print(f"Standard deviation: {statistics.stdev(samples):.3f} us/exec")
print("Results saved to:", filename)
