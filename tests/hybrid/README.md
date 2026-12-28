# RaceItUp hybrid balance tests

This optional runner uses the same [reference drives](../competition_balance.gd) and [balance report](../competition_report.py) as the CPU validation. It needs Python 3.9+ and the Godot 4.4.1 editor. Run these commands from the desktop repository root. Use `--godot PATH` if the editor is outside `.tools` and PATH.

## First run

Check all eight maps at all three difficulties and compare every trial with a second CPU-only run.

```sh
python3 tests/hybrid/run.py --samples 1 --workers 2 --compare
```

For the next 60,000-race validation, use the original 11-worker count and seed offset. Start this as a new run after existing jobs finish to avoid competing for CPU time.

```sh
python3 tests/hybrid/run.py --samples 2500 --workers 11 --seed 6194000 --strict
```

Each invocation creates a fresh directory under `.tools/hybrid/`. The path is printed at startup. An explicit `--output PATH` must be a new directory. Each process gets a private QA home. The runner neither attaches to existing jobs nor reads a player's saves. Original game files, the regular renderer and existing test commands are unchanged.

## Choosing a mode

| Flag | Behavior |
| --- | --- |
| `--mode auto` | Default. Try a hardware compute device. Fall back to the original CPU path if GPU setup fails. A failed numerical check stops the test. |
| `--mode gpu` | Require GPU-assisted testing. Unsupported hardware, shader errors or failed checks stop the run. |
| `--mode cpu` | Run the reference simulation with the same dynamic scheduling and no GPU setup. |
| `--compare` | Require GPU compute, then repeat the identical schedule on CPU. Fail on the first difference in any reported field. This doubles the number of races executed. |
| `--batch 12` | Queue up to 12 starts per batch. Each start includes Low, Medium and High. Smaller batches reduce time spent waiting for the final worker. |
| `--timeout 900` | Allow up to 900 seconds per worker batch. Increase for unusually slow hardware or large batches. |
| `--cap 120` or `--throttle` | Run speed-limited or throttle-only diagnostics. These do not qualify for strict full-speed validation. |
| `--strict` | Apply the existing full-speed report's sample, distribution, fairness and win-rate criteria. A short smoke run cannot establish those results. |

## How the work is divided

A temporary Godot project uses the Mobile renderer with Metal on macOS and Godot's default compute driver elsewhere. A small window may appear during setup. A single GPU dispatch handles two sets of independent calculations.

- The road table covers all nine chassis across one 200-metre road period. For each 25 cm square the shader tests all four wheels. When it can establish a uniform surface, the workers skip repeated patch and bump calculations. They still compute the road grade, curvature and grip with the original wheel loads. World Tour geometry, edges, bumps and mixed wet surfaces go through the original sampler.
- The driver table covers six headway groups and pairs of speeds in one-metre-per-second bins. It bounds the maximum braking reserve across the bin. Only a guaranteed headway decision uses the shortcut. Uncertain cases and inputs outside the bounds use the original driver function.

The shader produces integer decisions. Continuous physics, reactions, steering, randomness, collisions, finish times and rankings stay on the CPU. Workers reuse the same verified decisions without waiting for a GPU readback on every tick. GPU use is concentrated at startup. The coordinator gives each new batch to the next available CPU worker and merges by the original schedule index. Each race contributes exactly once to the report.

For each run, the runner copies the simulation sources and profile defaults. It exposes the reference loop as a callable batch in the copy. Only the hybrid copy substitutes the two test subclasses. If the source rules change, review [the shader](rules.glsl) and both overrides, then run `--compare`. The startup checks cover all 42,336 driver bins and 18,432 road samples including cell boundaries. They do not prove identical behavior for every possible race.

## Reading the results

- `compute.log` and `verify.log` record the device and numerical checks when GPU setup succeeds.
- `hybrid.log` or `cpu.log` contains ordered trial rows. The worker logs retain batch assignments and diagnostics. Never combine both logs from a comparison as one set of races.
- `report.md` contains the standard balance analysis. `options.json` records the parameters.
- `timings.json` records GPU setup and validation time, elapsed race time and the number of CPU decisions served by the GPU tables. Comparison mode adds the CPU time and the end-to-end speed ratio. Values above 1 mean the hybrid run was faster. Startup can dominate short runs. Compare equivalent runs on an otherwise idle machine before drawing conclusions about throughput.

Run the scheduler and failure-handling tests without launching Godot.

```sh
python3 -m unittest discover -s tests/hybrid -v
```
