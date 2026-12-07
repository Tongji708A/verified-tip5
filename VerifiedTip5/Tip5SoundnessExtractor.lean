import Mathlib.Data.Int.Basic

namespace VerifiedTip5.Tip5SoundnessExtractor

/-- Goldilocks prime `p = 2^{64} - 2^{32} + 1` used by Tip5. -/
def goldilocksP : ℕ := 2 ^ 64 - 2 ^ 32 + 1

/-- An AIR that checks only `b_i ∈ [0, 255]` and `∑ b_i 256^i ≡ x (mod p)`,
without a range check `< p`, accepts two distinct `u64` byte-splits of
`x = 2^{32} - 2`: the canonical representative and `2^{64} - 1`. -/
theorem omitting_lt_p_range_check_allows_two_distinct_u64_splits_for_same_field_element :
    let canonical := 2 ^ 32 - 2
    let nonCanonical := 2 ^ 64 - 1
    canonical < goldilocksP ∧
      ¬(nonCanonical < goldilocksP) ∧
      canonical ≠ nonCanonical ∧
      nonCanonical % goldilocksP = canonical % goldilocksP := by
  decide

/-- `gcd(3, p - 1) = 3`, so `x ↦ x^3` is not a bijection of `F_p`.
Tip5 uses `x^7` because `3` divides `2^{64} - 2^{32}`. -/
theorem x_cubed_fails_invertibility_on_goldilocks_prime :
    Nat.gcd 3 (goldilocksP - 1) = 3 ∧ 3 ≠ 1 := by
  decide

/-- The two `u64` witnesses differ by exactly one modulus:
`(2^{64} - 1) - (2^{32} - 2) = p`, so they are the same field element. -/
theorem dual_u64_splits_differ_by_one_goldilocks_modulus :
    (2 ^ 64 - 1) - (2 ^ 32 - 2) = goldilocksP := by
  decide

end VerifiedTip5.Tip5SoundnessExtractor
