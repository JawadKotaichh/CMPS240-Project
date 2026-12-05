
import csv
import os
import platform
import statistics
import subprocess
import sys
import time

if len(sys.argv) != 4:
    sys.exit(
        "Usage: python3 measure_overhead.py A|B|D baseline|protected RUN"
    )

mechanism, condition, run = sys.argv[1:]

if mechanism not in ("A", "B", "D"):
    sys.exit("Invalid mechanism")

if condition not in ("baseline", "protected"):
    sys.exit("Invalid condition")

if not run.isascii() or not run.isdecimal() or int(run) < 1:
    sys.exit("Run must be a positive integer")

run = int(run)

if os.getuid() == 0:
    sys.exit("Run as a normal user")

command = ["/usr/bin/true"]
warmup = 100
repetitions = 1000
batches = 10

os.makedirs("results", exist_ok=True)

filename = f"results/{mechanism}-{condition}-run{run}.csv"

if os.path.exists(filename):
    sys.exit(f"Refusing to overwrite existing results: {filename}")

print("Hostname:", platform.node())
print("Kernel:", platform.release())
print("Architecture:", platform.machine())
print("UID:", os.getuid())
print("Mechanism:", mechanism)
print("Condition:", condition)
print("Run:", run)
print("Command:", command)
print("Warm-up executions:", warmup)
print("Executions per batch:", repetitions)
print("Number of batches:", batches)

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

with open(filename, "x", newline="") as output:
    writer = csv.writer(output)
    writer.writerow(["batch", "microseconds_per_execution"])

    for index, sample in enumerate(samples, 1):
        writer.writerow([index, sample])

print(f"Mean: {statistics.mean(samples):.3f} us/exec")
print(f"Median: {statistics.median(samples):.3f} us/exec")
print(f"Standard deviation: {statistics.stdev(samples):.3f} us/exec")
print("Results saved to:", filename)

