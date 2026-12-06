# Part F — Comparative Evaluation

**Owners:** Both students

**Status:** Comparative Part A, Part B, and Part D bypass and overhead evaluation completed. See [the consolidated results](results/F-results.md).

## Objective

Compare the effectiveness, limitations, and end-to-end performance measurements of:

- Part A: Patched kernel
- Part B: Loadable kernel module
- Part D: eBPF LSM

## Evaluation files

- `bypass_tests.sh`: Canonical shared bypass evaluation script.
- `measure_overhead.py`: Shared performance benchmark.
- `overhead_bench.sh`: Original A/B benchmark, retained for provenance.
- `legacy/`: Original experimental scripts, retained for provenance.
- `results/`: Raw measurements, command logs, summaries, and comparative reports.
- `templates/`: Comparison table templates.

## Experimental conditions

Run tests as a normal user inside the project VM. Only the mechanism under evaluation should be active. The baseline must have no project-specific enforcement.

Use identical measurement conditions wherever possible. For Parts B and D, use the same stock kernel for baseline and protected measurements. For Part A, record the baseline and patched kernel builds and document any build differences.

Keep standard Linux hard-link protection unchanged. Distinguish hard-link setup failures from execution denials.

## Standardized evaluation commands

Run from the `part-f-evaluation` directory. Substitute A, B, or D for the mechanism being evaluated.

With enforcement inactive:

    ./bypass_tests.sh A baseline
    python3 measure_overhead.py A baseline 1

With the selected enforcement mechanism active:

    ./bypass_tests.sh A protected
    python3 measure_overhead.py A protected 1

Repeat the baseline and protected performance measurements with run number 2. For run 3, follow the documented measurement-order protocol.

Verify the enforcement state before each experiment. The script arguments only label the measurements; they do not activate or deactivate enforcement.

## Performance methodology

- Executable: `/usr/bin/true`
- Warm-up executions: 100 per run
- Executions per batch: 1,000
- Batches per run: 10
- Runs per condition: 3
- Measured executions per condition: 30,000
- Total measured executions per mechanism: 60,000
- Measurement unit: microseconds per execution

Each numbered measurement is saved separately. Existing measurement files and evaluation directories are protected against accidental overwriting.

## Consolidated results

The comparative bypass table, per-run and aggregate performance calculations, interpretation, environment differences, and limitations are documented in [results/F-results.md](results/F-results.md).

The machine-readable performance calculations are available in [results/F-performance-summary.csv](results/F-performance-summary.csv).

The detailed Part D record is available in [results/D-results.md](results/D-results.md).

## Evidence

- [Part A and Part B evidence](../evidence/person1/F/)
- [Part D evidence](../evidence/person2/F/)

## Status and remaining submission work

The Part F comparative analysis is complete for the recorded test plan. The installed-binary hard-link setup limitation and the non-matched cross-mechanism performance environments are documented in the consolidated report.

The remaining project submission work is separate from Part F: integrate the results into the final report, reproduce the required demonstrations, and prepare the project videos.
