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

Use a fresh working directory so the tracked results stay intact. From the repository root, install the analysis prerequisites and create an output directory in the VM:

    sudo apt install python3 file
    export PROJECT_ROOT="$PWD"
    cd "$(mktemp -d "$HOME/cmps240-evaluation.XXXXXX")"

Use the scripts from `$PROJECT_ROOT/part-f-evaluation` and keep the working directory outside the checkout. Select the baseline or protected kernel and policy state before each measurement. Use the stock kernel without a project loader for the B/D baseline, Part B's loaded module for protected B, and Part D's attached loader for protected D. Record the kernel used for each A condition. Remove any DKMS autoload configuration from the test environment before collecting baseline measurements.

For the overhead benchmark, substitute A, B, or D for the mechanism being measured. With enforcement inactive:

    python3 "$PROJECT_ROOT/part-f-evaluation/measure_overhead.py" A baseline 1

With the selected enforcement mechanism active:

    python3 "$PROJECT_ROOT/part-f-evaluation/measure_overhead.py" A protected 1

Repeat with run numbers 2 and 3 using the [measurement order](../docs/TESTING_PLAN.md#overhead). Appendix A.6 of the [project report](../report/CMPS240_Project_Report.pdf) records the original functional-test commands and condition labels. The test records and consolidated outcomes are linked below.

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

## Report and videos

The Part F comparative analysis is complete for the recorded test plan. The installed-binary hard-link setup limitation and the non-matched cross-mechanism performance environments are documented in the consolidated report.

The comparative results are discussed in the [project report](../report/CMPS240_Project_Report.pdf) and the [two final videos](../videos/README.md).
