import Mathlib.Data.Int.Basic

namespace VerifiedTip5.MontgomerySplitAndLookup

/-- Goldilocks prime `p = 2^{64} - 2^{32} + 1` used by Tip5. -/
def goldilocksP : ℕ := 2 ^ 64 - 2 ^ 32 + 1

/-- A `u32` pair `(hi, lo)` lies in `[0, p)` exactly when the high half is
strictly below `2^{32} - 1`, or the low half is zero (the canonical endpoint). -/
theorem goldilocks_less_than_p_characterization_by_u32_halves
    (hi lo : ℕ) (hhi : hi < 2 ^ 32) (hlo : lo < 2 ^ 32) :
    hi * (2 ^ 32) + lo < goldilocksP ↔ (hi < 2 ^ 32 - 1 ∨ lo = 0) := by
  unfold goldilocksP
  omega

/-- Byte lookups that fix `255` on the high half and `0` on the low half
preserve membership in the canonical Goldilocks range. -/
theorem endpoint_preserving_lookup_preserves_canonical_range
    (L_hi L_lo : ℕ → ℕ)
    (hHi : ∀ u, u < 2 ^ 32 →
      L_hi u < 2 ^ 32 ∧ (L_hi u = 2 ^ 32 - 1 ↔ u = 2 ^ 32 - 1))
    (hLo : ∀ v, v < 2 ^ 32 →
      L_lo v < 2 ^ 32 ∧ (L_lo v = 0 ↔ v = 0))
    (hi lo : ℕ) (hhi : hi < 2 ^ 32) (hlo : lo < 2 ^ 32) :
    hi * (2 ^ 32) + lo < goldilocksP ↔
      (L_hi hi) * (2 ^ 32) + (L_lo lo) < goldilocksP := by
  have hHi' := hHi hi hhi
  have hLo' := hLo lo hlo
  have hSrc :=
    goldilocks_less_than_p_characterization_by_u32_halves hi lo hhi hlo
  have hImg :=
    goldilocks_less_than_p_characterization_by_u32_halves
      (L_hi hi) (L_lo lo) hHi'.1 hLo'.1
  constructor
  · intro hlt
    apply hImg.mpr
    have hDisj : hi < 2 ^ 32 - 1 ∨ lo = 0 := hSrc.mp hlt
    cases hDisj with
    | inl hhiLt =>
        left
        have hNe : hi ≠ 2 ^ 32 - 1 := by omega
        have hImgNe : L_hi hi ≠ 2 ^ 32 - 1 := by
          intro hEq
          exact hNe (hHi'.2.mp hEq)
        omega
    | inr hlo0 =>
        right
        exact hLo'.2.mpr hlo0
  · intro hlt
    apply hSrc.mpr
    have hDisj : L_hi hi < 2 ^ 32 - 1 ∨ L_lo lo = 0 := hImg.mp hlt
    cases hDisj with
    | inl hHiLt =>
        left
        have hNe : L_hi hi ≠ 2 ^ 32 - 1 := by omega
        have hSrcNe : hi ≠ 2 ^ 32 - 1 := by
          intro hEq
          exact hNe (hHi'.2.mpr hEq)
        omega
    | inr hLo0 =>
        right
        exact hLo'.2.mp hLo0

/-- The unique `u32` pair equal to `p - 1` is the fixed endpoint `(2^{32} - 1, 0)`. -/
theorem goldilocks_predecessor_is_high_endpoint
    (hi lo : ℕ) (hhi : hi < 2 ^ 32) (hlo : lo < 2 ^ 32) :
    hi * (2 ^ 32) + lo = goldilocksP - 1 ↔ hi = 2 ^ 32 - 1 ∧ lo = 0 := by
  unfold goldilocksP
  have hhiBound : hi ≤ 2 ^ 32 - 1 := Nat.le_sub_one_of_lt hhi
  have hloBound : lo ≤ 2 ^ 32 - 1 := Nat.le_sub_one_of_lt hlo
  omega

end VerifiedTip5.MontgomerySplitAndLookup
