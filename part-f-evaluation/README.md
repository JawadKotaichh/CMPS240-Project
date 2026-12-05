
# Part F — Comparative Evaluation

**Owners:** Both students

**Status:** Part D evaluation complete.
Initial Part A and B evidence available.
Standardized A/B experiments and final comparison pending.

## Objective

Compare the effectiveness, limitations and performance
overhead of:

- Part A: Patched kernel
- Part B: Loadable kernel module
- Part D: eBPF LSM

## Evaluation files

- bypass_tests.sh: Canonical shared evaluation script.
- measure_overhead.py: Shared performance benchmark.
- overhead_bench.sh: Original A/B benchmark.
- legacy/: Original experimental scripts.
- results/: Raw experimental measurements and logs.
- templates/: Comparison table templates.

## Experimental conditions

Run tests as a normal user inside the project VM.

Only the mechanism under evaluation should be active.

The baseline must have no project-specific enforcement.

Use identical measurement conditions wherever possible.

For Parts B and D, use the same stock kernel for
baseline and protected measurements.

For Part A, preferably use a matched unmodified kernel
build for the baseline and the patched kernel for the
protected condition.

Document any unavoidable kernel or environment differences.

Keep standard Linux hard-link protection unchanged.
Distinguish setup failures from execution denials.

## Standardized evaluation

Run from the part-f-evaluation directory.

Substitute A, B or D for the mechanism being evaluated.

With enforcement inactive:

    ./bypass_tests.sh A baseline
    python3 measure_overhead.py A baseline 1

With the selected enforcement mechanism active:

    ./bypass_tests.sh A protected
    python3 measure_overhead.py A protected 1

Repeat the baseline and protected performance measurements
with run number 2.

For run 3, reverse the order: protected first, baseline second.

Verify the enforcement state before each experiment.
The script arguments only label the measurements; they
do not activate or deactivate enforcement.

## Performance methodology

- Executable: /usr/bin/true
- Warm-up executions: 100
- Executions per batch: 1,000
- Batches per run: 10
- Runs per condition: 3
- Total measured executions per mechanism: 60,000
- Measurement unit: microseconds per execution

Each numbered measurement is saved separately.

Existing measurement files and evaluation directories
are protected against accidental overwriting.

## Part D results

- Baseline mean: 367.002 microseconds per execution
- Protected mean: 344.707 microseconds per execution
- Apparent overhead: -6.07%
- Total measured executions: 60,000

The negative measured overhead does not establish
that eBPF accelerates command execution.

[Part D results](results/D-results.md)

[Part D evidence](../evidence/person2/F/)

## Initial Part A and B results

The original A/B experiments used different scripts,
targets and measurement conditions.

Their original scripts and evidence are preserved.

[Part A and B evidence](../evidence/person1/F/)

Protected execution times alone do not establish
percentage overhead.

## Remaining work

- Complete standardized Part A and B evaluations.
- Collect matched baseline and protected measurements.
- Complete the comparative results tables.
- Explain differences and experimental limitations.
- Integrate results into the final report and videos.

