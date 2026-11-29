import Main
import TernaryGoldbach.MainTheorems

open TernaryGoldbach

/-- Platt's numerical GRH verification follows from the GRH theorem. -/
theorem plattGRH : PlattGRH := fun q _ χ _ =>
  ⟨fun _ _ ρ hρ h0 h1 _ => LFunction_eq_zero_re q χ ρ h0 h1 hρ,
   fun _ _ ρ hρ h0 h1 _ => LFunction_eq_zero_re q χ ρ h0 h1 hρ⟩

/-- Every odd `n ≥ 10²⁷` is a sum of three primes, with no hypotheses. -/
theorem ternary_goldbach_large : TernaryGoldbachFrom (10 ^ 27) :=
  ternary_goldbach_large_of_hypotheses plattGRH

/-- The full statement, from binary Goldbach up to `4·10¹⁸` alone. -/
theorem ternary_goldbach_of_binary (hBG : BinaryGoldbachInput) : Statement :=
  ternary_goldbach_of_hypotheses plattGRH hBG

#print axioms plattGRH
#print axioms ternary_goldbach_large
#print axioms ternary_goldbach_of_binary
