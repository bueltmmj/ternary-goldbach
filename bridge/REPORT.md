# Technical report: removing `PlattGRH` from the Lean proof of ternary Goldbach

Branch `platt-grh-from-grh`, based on commit `330a61c` of
[calr3/ternary-goldbach](https://github.com/calr3/ternary-goldbach). Work done 2026-11-26 to
2026-11-29.

**Result in one paragraph.** The upstream project proves Helfgott's theorem in Lean subject to two
numerical hypotheses, `PlattGRH` and `BinaryGoldbachInput`. This branch derives `PlattGRH` from
the Lean proof of the Generalized Riemann Hypothesis in
[lsernau/grh-lean](https://github.com/lsernau/grh-lean), in 21 lines, without changing any
upstream Lean file. Lean's Comparator accepted the resulting theorems on the three standard
axioms. `BinaryGoldbachInput` is not addressed and remains a hypothesis of the full statement.

## 1. The original problem and its outstanding proof obligations

**The theorem.** The ternary Goldbach conjecture says every odd integer greater than 5 is a sum of
three primes. H. A. Helfgott proved it in 2013 (book version: arXiv:1501.05438v2): an analytic
argument for `n ≥ 10²⁷`, and published computations below that.

**The Lean development.** `calr3/ternary-goldbach` formalizes that proof. Its two main theorems,
in `TernaryGoldbach/MainTheorems.lean`, are:

```lean
theorem ternary_goldbach_large_of_hypotheses (hGRH : PlattGRH) :
    TernaryGoldbachFrom (10 ^ 27)

theorem ternary_goldbach_of_hypotheses (hGRH : PlattGRH) (hBG : BinaryGoldbachInput) :
    Statement
```

They use no `sorry` and only the axioms `propext`, `Classical.choice` and `Quot.sound`.

**Outstanding obligations upstream, at the base commit.**

| Obligation | What it says | Source it stands for |
|---|---|---|
| `PlattGRH` | For primitive Dirichlet characters of conductor `q`, zeros of `L(s, χ)` in the critical strip lie on the line `Re s = 1/2`, up to height `10⁸/q` for odd `q ≤ 3·10⁵`, and up to `max(10⁸/q, 200 + 7.5·10⁷/q)` for even `q ≤ 4·10⁵` | D. Platt's numerical verification |
| `BinaryGoldbachInput` | Every even `n` with `4 ≤ n ≤ 4·10¹⁸` is a sum of two primes | Oliveira e Silva, Herzog, Pardi, Math. Comp. 83 (2014) |

Both are stated in `TernaryGoldbach/Statement.lean` and explained in `HYPOTHESES.md`. Neither is
formalized upstream.

**Comparator status upstream.** After this branch's base commit, upstream recorded an independent
Comparator pass of the two-hypothesis theorems by Steve Hubbard, at the earlier commit `2301f04`
(98 h 27 min; see upstream `comparator/README.md`). That run keeps both hypotheses.

## 2. How the proof machinery was applied

**What was used.** One theorem from the compact edition of `lsernau/grh-lean` (directory
`grh-compact`, commit `72fead1`), in `src/Main.lean`:

```lean
theorem LFunction_eq_zero_re : DirichletLZerosOnLine
```

where `src/Statements.lean`, which imports only Mathlib, defines

```lean
def DirichletLZerosOnLine : Prop :=
  ∀ (N : ℕ) [NeZero N] (χ : DirichletCharacter ℂ N) (s : ℂ),
    0 < s.re → s.re < 1 → DirichletCharacter.LFunction χ s = 0 → s.re = 1 / 2
```

That repository describes itself as a shorter rewriting of Levent Alpöge's Lean proof. No other
proof development is imported, and nothing inside the GRH proof is modified or relied on beyond
this one statement.

**Why it applies directly.** `PlattGRH` restricts the same conclusion to primitive characters,
bounded conductor and bounded height. `LFunction_eq_zero_re` has none of those restrictions, so
`PlattGRH` is an instance of it: the conductor, parity and height bounds are simply not needed.
Both statements are written with Mathlib's `DirichletCharacter.LFunction`, and both projects pin
the same Lean (v4.35.0) and the same Mathlib commit (`56a00585`), so no translation layer is
required.

**The derivation** (`Bridge.lean`, complete):

```lean
import Main
import TernaryGoldbach.MainTheorems

open TernaryGoldbach

theorem plattGRH : PlattGRH := fun q _ χ _ =>
  ⟨fun _ _ ρ hρ h0 h1 _ => LFunction_eq_zero_re q χ ρ h0 h1 hρ,
   fun _ _ ρ hρ h0 h1 _ => LFunction_eq_zero_re q χ ρ h0 h1 hρ⟩

theorem ternary_goldbach_large : TernaryGoldbachFrom (10 ^ 27) :=
  ternary_goldbach_large_of_hypotheses plattGRH

theorem ternary_goldbach_of_binary (hBG : BinaryGoldbachInput) : Statement :=
  ternary_goldbach_of_hypotheses plattGRH hBG
```

## Relation to Zeta23 / RHRC

This work does not use the RHRC framework
([HMarcusWH/zeta-23-lean](https://github.com/HMarcusWH/zeta-23-lean)).

**Version caveat.** The statements below describe RHRC as read at commit `28922c5`
(2026-11-29). That repository changes often, and later versions may differ.

`PlattGRH` concerns zeros of Dirichlet L-functions for every primitive character of conductor up
to `4·10⁵`. At that commit, RHRC's terminal theorem is Mathlib's `RiemannHypothesis`, which covers
the zeta function only (the conductor-1 case), and its Dirichlet results are proportion theorems
(at least 2/3 of zeros on the line), which do not exclude zeros off the line. Neither implies
`PlattGRH`.

Both projects draw on `lsernau/grh-lean` at commit `72fead1`: RHRC ports arithmetic from it
without importing its RH or GRH theorems, while this branch imports its theorem
`LFunction_eq_zero_re` directly.

RHRC's proof was not examined for this report.

**In brief**

| | RHRC at `28922c5` | Needed for `PlattGRH` |
|---|---|---|
| Zeta function | all zeros on the line (`RiemannHypothesis`) | covered, conductor 1 only |
| Dirichlet L-functions | at least 2/3 of zeros on the line | all zeros on the line, conductor up to `4·10⁵` |

* **Versions:** RHRC is on Lean v4.33.0-rc2 and a different Mathlib commit, so its results would
  need porting to Lean v4.35.0 before they could be imported here.
* **Attribution:** RHRC's notices credit the ported arithmetic to Levent Alpöge with Claude and
  Anthropic.
* **What would change this:** an RHRC theorem that every zero of `L(s, χ)` with `0 < Re s < 1`
  has `Re s = 1/2`, for all primitive characters of conductor up to `4·10⁵`, on the three standard
  axioms. `Bridge.lean` could then use it in place of `LFunction_eq_zero_re`, after a fresh build
  and Comparator run.

## 3. Modifications made

No existing Lean file of the upstream project, of RSBounds or of the GRH proof was changed.

| File | Change |
|---|---|
| `Bridge.lean` | new: the derivation above |
| `BridgeChallenge.lean` | new: Comparator challenge. The definitions are copied verbatim from upstream `Challenge.lean` (generated by a script, not retyped); the three statements follow with `sorry` |
| `BridgeSolution.lean` | new: `import Bridge` |
| `comparator/bridge-config.json` | new: Comparator configuration |
| `comparator/bridge-run.sh` | new: the Comparator run script |
| `lakefile.lean` | 12 lines appended: `require GRH …` and three `lean_lib` entries |
| `lake-manifest.json` | one entry added for GRH; every other pin unchanged |
| `BRIDGE.md`, `bridge/` | new: documentation, logs, scripts |

**One difference between what was checked and what is committed.** During the builds and the
Comparator run, the GRH proof was a local copy of `grh-compact` at `72fead1`. The committed
`lakefile.lean` pins the same commit from GitHub instead, so that the branch builds elsewhere.
`bridge/as-run/` holds the `lakefile.lean` and `lake-manifest.json` exactly as used in the
Comparator run. See section 6 for what was and was not re-checked.

## 4. Exact results and verification methodology

### Results

| Theorem | Statement | Hypotheses |
|---|---|---|
| `plattGRH` | `PlattGRH` | none |
| `ternary_goldbach_large` | every odd `n ≥ 10²⁷` is a sum of three primes | none |
| `ternary_goldbach_of_binary` | every odd `n > 5` is a sum of three primes | `BinaryGoldbachInput` |

All three depend only on `propext`, `Classical.choice`, `Quot.sound`.

### Inputs

| Input | Version |
|---|---|
| calr3/ternary-goldbach | `330a61c74684d9da2950697ff068a9965592f3ac` |
| Garald1/RSBounds | `82d7a55f02e52cd071cd8ed800cc889a23ad3e61` (as pinned upstream) |
| lsernau/grh-lean, `grh-compact` | `72fead102f663d5c7a407964a13dc0cf9d977207` |
| Lean | v4.35.0 (commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`) |
| Mathlib | `56a005855ea17e0b0958f73ec801ae140b0a1679` |
| Other pins | as in `lake-manifest.json`; compared with upstream's and unchanged |

Mathlib's compiled files came from its public cache (`lake exe cache get`). Everything else was
compiled from source.

### Checks, in order

| # | Check | Date (UTC) | Outcome | Raw log |
|---|---|---|---|---|
| 1 | Clean build of GRH, the Goldbach project and `Bridge` | 2026-11-26 | success, 12,706 jobs, 2 h 10 min | `bridge/logs/build-20261126.log.gz` |
| 2 | Clean build on a second machine, adding `BridgeChallenge` and `BridgeSolution` | 2026-11-27/28 | success, 12,710 jobs, 2 h 00 min | `bridge/logs/build-20261127.log.gz` |
| 3 | `lake comparator --config comparator/bridge-config.json` | 2026-11-28/29 | accepted, exit code 0, 30 h 14 min | `comparator/bridge-run-20261128.log.gz` |
| 4 | Rebuild with the GRH dependency pinned from GitHub | 2026-11-29 | success, nothing recompiled | `bridge/logs/pin-check-20261129.log.gz` |

Checks 1 and 2 each end with `#print axioms` reporting `[propext, Classical.choice, Quot.sound]`
for all three theorems. The only `sorry` warnings in any log are the three intended ones in
`BridgeChallenge.lean`.

### What Comparator establishes

Comparator (`lake comparator`, part of Lean v4.35.0) builds and exports the challenge and the
solution inside a `bubblewrap` sandbox, then:

1. checks that every declaration used in the three statements is the same in the challenge and in
   the solution, so the theorems say what `BridgeChallenge.lean` says, in Mathlib's terms only;
2. checks that the three proofs use no axiom outside the permitted list;
3. replays the whole solution environment, including the GRH proof, the Goldbach proof and
   RSBounds, in Lean's kernel.

Final lines of the log:

```
Running Lean default kernel on solution
Lean default kernel accepts the solution
Your solution is okay!

real    1813m46.643s
=== 2026-11-29T08:11:57Z done
VERDICT exit code 0
```

Only Lean's default kernel was used; no external kernel (`--paranoid`, nanoda) was run.

### Other steps taken

* Before the first build, the three source trees were scanned by pattern for code with side
  effects at build time (process spawning, file writes, `@[extern]`, `run_cmd`, `initialize`,
  network use). This was a text search, not an audit.
* `bridge/SHA256SUMS` lists checksums of the files in this report.

## 5. Computational requirements

| Step | Machine | Wall time | Memory | Notes |
|---|---|---|---|---|
| Build (check 1) | AWS c7i.8xlarge: 32 vCPU (Xeon 8488C), 61 GB | 2 h 10 min | not recorded | GRH 20 min, Goldbach project 1 h 49 min, `Bridge` 11 s |
| Build (check 2) | same type | 2 h 00 min | sampled up to about 40 GB | one `lake build` of all targets |
| Comparator export | AWS r8a.xlarge: 4 cores (EPYC 9R45), 30 GB | about 41 min | export process about 17 GB | single-threaded |
| Comparator kernel replay | same | about 29 h 18 min | checker about 10 GB; about 21 GB in use overall | single-threaded, no progress output |
| Comparator total | same | 30 h 14 min | | |

* **Build cost:** roughly 64 core-hours. A 32 GB swap file was configured; it was not needed
  during the Comparator run and its use during the builds was not recorded.
* **Disk:** 58 GB used on the build machine in total, of which the project's `.lake` directory is
  28 GB.
* **Cloud cost:** about 17 USD on-demand for checks 2 and 3 together, including idle time.
* **Scaling:** more cores shorten the build only. The replay runs on one core, so its time depends
  on single-core speed. For comparison, the upstream-recorded run of the two-hypothesis theorems
  took about 94 h of replay on an i7-9750H.

## 6. Remaining open obligations and limitations

**Open obligation.**

* `BinaryGoldbachInput` is still assumed by `ternary_goldbach_of_binary`. It cannot be derived
  from GRH as stated, and the range is far too large to check in Lean's kernel directly. Reducing
  the range first would need new formalizations (for example a prime-gap bound under RH, and a
  GRH-based treatment of large `n` below `10²⁷`); none of that is attempted here.

**Dependence on the GRH proof.**

* Everything here is conditional on `lsernau/grh-lean` being a correct proof. Its own README says
  it has passed machine checks only and that no mathematician has read it through. This branch
  adds a kernel replay of it, and nothing more.
* What a kernel replay does guarantee is that the result follows from Lean's logic, the three
  axioms and Mathlib's definitions; it does not depend on how the GRH repository words its
  statements, because the challenge file uses Mathlib's definitions only.

**Limits of the verification.**

* One Comparator run, on one machine, by one party. It has not been independently reproduced.
* The committed configuration (GRH pinned from GitHub) was not built from scratch and was not
  itself put through Comparator. The source trees of the local copy and of the GitHub pin were
  compared and are identical, and check 4 rebuilt with the pin using the existing compiled files.
* The Comparator sandbox was `bubblewrap` with unprivileged user namespaces. The inputs are the
  projects' own published code, not adversarial submissions.
* Trust base: the Lean kernel, Mathlib (including its prebuilt cache), Lake, and the operating
  system and hardware of the machines used.
* The base commit is `330a61c`. Later upstream commits (documentation and one docstring) are not
  included.
* The hypotheses' faithfulness to the cited papers is upstream's analysis (`HYPOTHESES.md`); it
  was not re-examined here, and matters only for `BinaryGoldbachInput` now.

## 7. Reproducing

Prerequisites are those of upstream `COMPARATOR.md`: Linux, `git`, `curl`, `bubblewrap`, and
`elan`. Then:

```sh
git clone https://github.com/bueltmmj/ternary-goldbach
cd ternary-goldbach
git checkout platt-grh-from-grh
bridge/scripts/reproduce.sh            # build, print axioms
comparator/bridge-run.sh               # Comparator; run inside tmux, takes more than a day
```

`bridge/scripts/reproduce.sh` runs `lake exe cache get` and
`lake build Bridge BridgeChallenge BridgeSolution`. It collects the commands that were run by
hand; the script itself has not been run end to end.

To reproduce the exact configuration of the Comparator run instead, copy `grh-compact` at
`72fead1` to `.lake/local/grh-compact` and replace `lakefile.lean` and `lake-manifest.json` with
the files in `bridge/as-run/`.

## 8. Contents

| Path | What |
|---|---|
| `Bridge.lean`, `BridgeChallenge.lean`, `BridgeSolution.lean` | source |
| `lakefile.lean`, `lake-manifest.json`, `lean-toolchain` | dependency pins (committed configuration) |
| `bridge/as-run/` | dependency files as used in the Comparator run |
| `comparator/bridge-config.json` | Comparator configuration |
| `comparator/bridge-run.sh` | Comparator run script |
| `comparator/bridge-run-20261128.log.gz` | raw Comparator log |
| `bridge/logs/` | raw build logs and the pin-check log |
| `bridge/scripts/` | build scripts as run, and `reproduce.sh` |
| `bridge/SHA256SUMS` | checksums |
| `BRIDGE.md` | short overview |
