import Mathlib.Algebra.Ring.Defs
import Mathlib.Tactic.Ring

namespace VerifiedTip5.HybridLookupMonomialWidth16

/-- Two auxiliary columns turn the degree-7 S-box `x^7` into three degree-≤3 AIR rows:
`y = x²`, `z = x³`, `out = x · z² = x^7`. -/
theorem two_aux_columns_reduce_x_pow_7_to_degree_3_air_constraints
    {R : Type*} [CommRing R] (x y z out : R)
    (hy : y = x * x) (hz : z = x * y) (hout : out = x * (z * z)) :
    out = x ^ 7 := by
  subst y
  subst z
  subst out
  ring

/-- `x^7` factors as `x` times the square of `x^3`, matching the degree-3 AIR schedule. -/
theorem x_pow_7_factors_as_x_times_square_of_x_cubed {R : Type*} [CommRing R] (x : R) :
    x ^ 7 = x * ((x * (x * x)) * (x * (x * x))) := by
  ring

/-- Five Tip5 rounds, four hybrid lookup lanes, eight bytes each: 160 byte lookups.
A full 16-lane state lookup is `5 * 16 * 8 = 640`, so the hybrid budget is `4×` smaller. -/
theorem hybrid_4_lookup_lanes_cut_byte_lookups_by_4x_over_full_16_lookup :
    5 * 4 * 8 = 160 ∧ 5 * 16 * 8 = 640 ∧ 640 / 160 = 4 := by
  decide

end VerifiedTip5.HybridLookupMonomialWidth16
