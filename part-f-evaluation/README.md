
# Part F — Comparative Evaluation

**Owners:** Both students

**Status:** Part D evaluation complete. Parts A and B pending.

## Objective

Compare the effectiveness, limitations and performance
overhead of the three command restriction mechanisms:

- Part A: Patched kernel
- Part B: Loadable kernel module
- Part D: eBPF LSM

## Evaluation files

- bypass_tests.sh: Shared evaluation script.
- measure_overhead.py: Part D performance benchmark.
- templates/: Shared comparison table templates.
- results/: Raw measurements and experimental results.

## Evaluation methodology

Each mechanism must be evaluated independently.

The baseline condition must have no project-specific
enforcement active.

The protected condition must have only the mechanism
under evaluation active.

Use the same normal user, executable, arguments and
test environment wherever possible.

Part A requires its custom kernel. Parts B and D
use the stock Ubuntu kernel.

## Part D reproduction

Follow the build and environment instructions in
../part-d-ebpf/README.md.

From the part-f-evaluation directory, with enforcement
inactive:

```bash
./bypass_tests.sh D baseline
python3 measure_overhead.py baseline
```

Activate Part D in a separate terminal using its
common baseline blocklist.

Then run:

```bash
./bypass_tests.sh D protected
python3 measure_overhead.py protected
```

The evaluation script requires new output directories.
Archive existing results before repeating a condition.

The performance script writes condition-specific files.
Preserve each run separately before repeating it.

## Part D results

- Baseline mean: 367.002 microseconds per execution.
- Protected mean: 344.707 microseconds per execution.
- Apparent overhead: -6.07%.
- Total measured executions: 60,000.

The negative measured overhead does not establish
that eBPF accelerates command execution.

See the complete results:

[Part D evaluation results](results/D-results.md)

[Part D evaluation evidence](../evidence/person2/F/)

## Remaining work

- Evaluate Part A.
- Evaluate Part B.
- Collect comparable overhead measurements.
- Complete the cross-mechanism comparison table.
- Explain the observed differences.
- Integrate results into the final report and videos.

Part F remains partially complete until all three
implementations have been evaluated.

