import Lake
open Lake DSL

package TernaryGoldbach

require mathlib from git "https://github.com/leanprover-community/mathlib4" @ "v4.35.0"

-- Helfgott's RSBounds (Garald1/RSBounds), pinned to the commit checked so far. It proves [H, (2.21)]
-- (`RamareMoebius`, from `mobius003.tex`) and [H, (2.14)]–(2.19) with [H]'s constants and ranges. RSBounds in
-- turn requires this repository (as `TernaryGoldbach`, at `192ca57`). Lake resolves that requirement
-- to this package instead of fetching the older commit, so RSBounds is compiled against the current
-- modules. Only the RSBounds modules that `TernaryGoldbach` imports, and their dependencies, are built.
require RSBounds from git "https://github.com/Garald1/RSBounds" @
  "82d7a55f02e52cd071cd8ed800cc889a23ad3e61"

-- Each theorem takes as `Fact` instances only the hypotheses its proof uses; the
-- `unusedSectionVars` linter (on by default) reports a hypothesis a theorem takes but does not use.
@[default_target] lean_lib TernaryGoldbach

-- The search for the prime-ladder hints (`LadderHints.lean`) runs during elaboration; compiling it
-- to native code makes it fast. The hints are only a guide: the kernel checks every rung.
lean_lib LadderHints where
  precompileModules := true

-- leanprover/comparator: `Challenge` states the main theorems (with `sorry`), `Solution` proves
-- them. See `comparator/README.md`.
lean_lib Challenge

lean_lib Solution

-- Added in this fork: the compact GRH proof (lsernau/grh-lean at 72fead1), the derivation of
-- `PlattGRH` from it (`Bridge.lean`), and a Comparator challenge/solution pair for the resulting
-- theorems. See `BRIDGE.md`.
require GRH from git "https://github.com/lsernau/grh-lean" @
  "72fead102f663d5c7a407964a13dc0cf9d977207" / "grh-compact"

lean_lib Bridge

lean_lib BridgeChallenge

lean_lib BridgeSolution
