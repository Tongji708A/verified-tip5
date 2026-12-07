import Mathlib.Data.Int.Basic

namespace VerifiedTip5.GoldilocksPrimeReduction

/-- Goldilocks prime `p = 2^{64} - 2^{32} + 1` used by Tip5. -/
def goldilocksP : ℕ := 2 ^ 64 - 2 ^ 32 + 1

/-- `2^{64} ≡ 2^{32} - 1 (mod p)`, the one-limb hardware reduction identity. -/
theorem two_pow_64_reduces_to_two_pow_32_minus_one :
    (2 ^ 64) % goldilocksP = 2 ^ 32 - 1 := by
  decide

/-- `2^{96} ≡ -1 (mod p)`, so `2^{32}` is a primitive 6th root of unity and `2^{192} ≡ 1`. -/
theorem two_pow_96_is_minus_one_mod_goldilocks :
    (2 ^ 96 + 1) % goldilocksP = 0 := by
  decide

/-- `gcd(7, p - 1) = 1`, so `x ↦ x^7` is a bijection of `F_p`. -/
theorem exponent_7_coprime_to_goldilocks_totient :
    Nat.gcd 7 (goldilocksP - 1) = 1 := by
  decide

end VerifiedTip5.GoldilocksPrimeReduction
