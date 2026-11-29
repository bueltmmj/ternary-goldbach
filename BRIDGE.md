# Deriving `PlattGRH` from a Lean proof of GRH

This branch adds a short derivation that removes the `PlattGRH` hypothesis from the main theorems,
using the Lean proof of the Generalized Riemann Hypothesis published at
[lsernau/grh-lean](https://github.com/lsernau/grh-lean). It changes none of this repository's
existing Lean files.

It is based on commit `330a61c` of
[calr3/ternary-goldbach](https://github.com/calr3/ternary-goldbach).

The full technical report, with raw logs, scripts and reproduction steps, is in
[`bridge/REPORT.md`](bridge/REPORT.md).

## What it proves

`Bridge.lean` (21 lines) proves three theorems:

| Theorem | Statement |
|---|---|
| `plattGRH` | `PlattGRH`, the first of the two numerical hypotheses |
| `ternary_goldbach_large` | Every odd `n ≥ 10²⁷` is a sum of three primes, with no hypotheses |
| `ternary_goldbach_of_binary` | Every odd `n > 5` is a sum of three primes, given `BinaryGoldbachInput` |

`plattGRH` applies `LFunction_eq_zero_re` from the GRH proof. The other two apply this
repository's `ternary_goldbach_large_of_hypotheses` and `ternary_goldbach_of_hypotheses` to it.

**The second hypothesis is not addressed.** The full statement still assumes
`BinaryGoldbachInput` (every even `4 ≤ n ≤ 4·10¹⁸` is a sum of two primes).

## What it depends on

| Input | Version |
|---|---|
| This repository | `330a61c74684d9da2950697ff068a9965592f3ac` |
| [Garald1/RSBounds](https://github.com/Garald1/RSBounds) | `82d7a55f02e52cd071cd8ed800cc889a23ad3e61` (as pinned upstream) |
| [lsernau/grh-lean](https://github.com/lsernau/grh-lean), directory `grh-compact` | `72fead102f663d5c7a407964a13dc0cf9d977207` |
| Lean | v4.35.0 |
| Mathlib | `56a005855ea17e0b0958f73ec801ae140b0a1679` (both projects pin it) |

The result is only as sound as the GRH proof it imports. That proof was published on
2026-11-25. Lean's kernel accepts it on the three standard axioms, and the Comparator run below
replays it, but this branch makes no claim about review of it by anyone else.

## Files added or changed

| File | Purpose |
|---|---|
| `Bridge.lean` | the derivation |
| `BridgeChallenge.lean` | Comparator challenge: the definitions of `Challenge.lean`, copied verbatim, then the three statements with `sorry` |
| `BridgeSolution.lean` | Comparator solution: imports `Bridge` |
| `comparator/bridge-config.json` | Comparator configuration for the three theorems |
| `comparator/bridge-run.sh` | the script that ran Comparator |
| `comparator/bridge-run-20261128.log.gz` | the full log of the accepted run |
| `lakefile.lean` | adds the GRH dependency and the three libraries |
| `lake-manifest.json` | adds the GRH entry; all other pins unchanged |

## Checks done

**Build.** Two builds from clean checkouts on 32-core machines succeeded, each in about 2 hours:
`Bridge` on 2026-11-26 (12,706 jobs), and `Bridge`, `BridgeChallenge` and `BridgeSolution` on
2026-11-27 (12,710 jobs). `#print axioms` reports `[propext, Classical.choice, Quot.sound]` for
all three theorems.

**Comparator.** `lake comparator --config comparator/bridge-config.json` accepted all three
theorems, permitting only `propext`, `Quot.sound` and `Classical.choice`:

```
Running Lean default kernel on solution
Lean default kernel accepts the solution
Your solution is okay!

real    1813m46.643s
=== 2026-11-29T08:11:57Z done
VERDICT exit code 0
```

The run took 30 h 14 min: about 41 min exporting `BridgeSolution`, and about 29 h 18 min in the
single-threaded kernel replay. Machine: 4 cores (AMD EPYC 9R45), 30 GB, Linux 7.0.0-1018-aws,
bubblewrap 0.11.1. The replay peaked near 10 GB; the export process near 17 GB.

## Limits

* One Comparator run, on one machine, by one party. Nobody else has reproduced it.
* During the Comparator run the GRH proof was a local copy of `grh-compact` at `72fead1`, placed
  under `.lake/local/`. This branch instead pins the same commit from GitHub, so that it builds
  elsewhere. The two source trees were compared and are identical, and the build was re-checked
  with the GitHub pin using the already compiled files (nothing was recompiled). It has not been
  built from scratch or run through Comparator in exactly this configuration.
* `comparator/bridge-run.sh` is the script that was run, with its hard-coded directory made
  relative.
* The base commit is `330a61c`. Upstream `main` has moved since; the later commits change
  documentation and one docstring.

## Reproducing

Follow `COMPARATOR.md` for the prerequisites, then from the repository root:

```sh
lake exe cache get
lake build Bridge BridgeChallenge BridgeSolution
comparator/bridge-run.sh
```

The build needs about 64 core-hours and at least 32 GB of memory. Comparator needs about 20 GB
and more than a day on one fast core.
