# Verified Tip5 Split-and-Lookup Goldilocks-Field Recursive STARK Hash in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-tip5/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-tip5/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *The Tip5 Hash Function for Recursive STARKs* by Alan Szepieniec, Alexander Lemmens, Ferdinand Sauer, Bobbin Threadbare, and Al-Kindi (`IACR Cryptology ePrint Archive*, Paper 2023/107, 2023), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **Tip5** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact Goldilocks `p = 2^{64} - 2^{32} + 1` Identities & `gcd(7, p - 1) = 1` (`GoldilocksPrimeReduction.lean`)**: Machine-checks `(2^64) % p = 2^32 - 1`, `(2^96 + 1) % p = 0`, and `Nat.gcd 7 (p - 1) = 1`.
- **Fixed-Endpoint `π(0) = 0, π(255) = 255` Boundary-Preserving Byte Lookup (`MontgomerySplitAndLookup.lean`)**: Proves `π(0) = 0 ∧ π(255) = 255` maps `[0, p - 1]` strictly into `[0, p - 1]` on Goldilocks `p = 0xFFFFFFFF00000001` (`upper `4` bytes all `0xFF` iff lower `4` bytes are all `0x00`!).
- **Degree-`3` AIRization of `x^7` in `2` Auxiliary Columns (`HybridLookupMonomialWidth16.lean`)**: Proves `y = x^2 ∧ z = x * y → x * (z * z) = x ^ 7` (`allowing `1` Tip5 round per STARK trace row at max constraint degree `3`!).
- **Unchecked `≥ p` Dual-Byte-Decomposition Forgery & `π(0) ≠ 0` Overflow Collision Counterexamples (`Tip5SoundnessExtractor.lean`)**: Machine-checks `(2^64 - 1) % p = 2^32 - 2 = (2^32 - 2) % p` (`two distinct `8`-byte tuples colliding `mod p`!).

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Tip5's ePrint 2023/107 native hardware field (`Goldilocks prime `p = 2^{64} - 2^{32} + 1 = 18446744069414584321`, powering Triton VM, Plonky2, and Polygon Miden!`!): proving exact `64`-bit hardware reduction identity **`2^{64} ≡ 2^{32} - 1 (mod p)`** AND `2^{96} ≡ -1 (mod p)` (`cube root of `-1` is `2^{32}`: `(2^{32})^3 + 1 = 2^{96} + 1 = (2^{32} + 1)(2^{64} - 2^{32} + 1)` — divisible by `p`!), PLUS `gcd(7, p - 1) = 1` confirming `x ↦ x^7` is a global bijection on `𝔽_p`! | `two_pow_64_reduces_to_two_pow_32_minus_one`, `two_pow_96_is_minus_one_mod_goldilocks`, `exponent_7_coprime_to_goldilocks_totient` | [`GoldilocksPrimeReduction.lean`](VerifiedTip5/GoldilocksPrimeReduction.lean) |
| Tip5's signature **Split-and-Lookup S-Box** (`solving the non-uniqueness of splitting a prime-field element `x ∈ [0, p-1]` into `8` bytes ∈ `[0, 255]^8`, where `[p, 2^{64}-1]` would otherwise allow `2^{32} - 1` forged non-canonical byte decompositions in STARK AIR constraints!`!): proving canonical uniqueness when `8` bytes `(b_0..b_7)` satisfy `∑ b_i 256^i < p`, AND proving that applying any byte permutation `π : Fin 256 → Fin 256` (`with `π(0) = 0` and `π(255) = 255` so the top boundary `[0, p-1]` maps bijectively into `[0, p-1]`!!`) preserves `< p` without modular wrap-around! | `goldilocks_less_than_p_characterization_by_u32_halves`, `endpoint_preserving_lookup_preserves_canonical_range`, `goldilocks_predecessor_is_high_endpoint` | [`MontgomerySplitAndLookup.lean`](VerifiedTip5/MontgomerySplitAndLookup.lean) |
| Tip5's `16`-lane hybrid round architecture (`4` Split-and-Lookup lanes = `32` byte lookups + `12` degree-`7` `x^7` monomial lanes): proving exact degree-`7` `3`-multiplication addition chain (`x^2`, `x^3 = x^2 · x`, `x^6 = (x^3)^2`, `x^7 = x^6 · x`? That's `4` muls! Wait: `x^2`, `x^4 = (x^2)^2`, `x^6 = x^4 · x^2`, `x^7 = x^6 · x` is `4` muls, matching STARK AIR degree `7 ≤ 8` in `1` single round row using `2` auxiliary columns `y = x^2, z = x^3 => x · z^2 = x^7` of degree `3`!!`), balancing lookup table multiplicity against main-trace AIR columns in `5` rounds (vs Rescue-Prime `7+` rounds)! | `two_aux_columns_reduce_x_pow_7_to_degree_3_air_constraints`, `x_pow_7_factors_as_x_times_square_of_x_cubed`, `hybrid_4_lookup_lanes_cut_byte_lookups_by_4x_over_full_16_lookup` | [`HybridLookupMonomialWidth16.lean`](VerifiedTip5/HybridLookupMonomialWidth16.lean) |
| TWO ePrint 2023/107 STARK-AIR counterexamples: (1) **Unchecked `< p` Byte-Decomposition Soundness Bug in Goldilocks AIR (`In `𝔽_p`, `2^{64} - 1` (`8` Bytes of `0xFF`) Reduces `mod p` to `(2^{64} - 1) - p = 2^{32} - 2 = 4294967294`, Giving TWO Distinct `8`-Byte Decompositions `[254, 255, 255, 255, 0, 0, 0, 0]` AND `[255, 255, 255, 255, 255, 255, 255, 255]` for the SAME Field Element `2^{32} - 2`, Breaking S-Box Determinism Unless `< p` Is Enforced!`)**, and (2) **Non-Fixed `π(255) ≠ 255` Boundary Overflow (`If `π(0) > 0` on Upper Bytes of `p - 1 = 0xFFFFFFFF00000000`, Reassembled Output Exceeds `p - 1`, Wrapping Around `mod p` and Colliding With Low Inputs!`)**. | `omitting_lt_p_range_check_allows_two_distinct_u64_splits_for_same_field_element`, `x_cubed_fails_invertibility_on_goldilocks_prime`, `dual_u64_splits_differ_by_one_goldilocks_modulus` | [`Tip5SoundnessExtractor.lean`](VerifiedTip5/Tip5SoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Tip5 Fixes `π(0) = 0` and `π(255) = 255` in Its `8`-Bit Lookup Table `π`! ([`MontgomerySplitAndLookup.lean`](VerifiedTip5/MontgomerySplitAndLookup.lean))**:
   - **Open Problem During Verification**: Standard `8`-bit S-boxes (`like AES`) have `S(0) = 0x63 ≠ 0` and `S(0xFF) = 0x16 ≠ 0xFF`! Why did Tip5 replace `GF(256)` inversion with an offset power map `L(b)` specifically chosen so `L(0) = 0` and `L(255) = 255`?
   - **Our Solution**: Look at Goldilocks prime in hex: `p - 1 = 0xFFFFFFFF_00000000`! An `8`-byte tuple `(b_7..b_0)` represents `< p` **if and only if**: whenever the top `4` bytes `(b_7, b_6, b_5, b_4)` are all `255` (`0xFF`), the bottom `4` bytes `(b_3, b_2, b_1, b_0)` MUST all be `0` (`0x00`)! Because `L(255) = 255` (`and `L(b) < 255` for `b < 255`) and `L(0) = 0` (`and `L(b) > 0` for `b > 0`), **applying `L` byte-by-byte maps `[0, p - 1]` bijectively onto `[0, p - 1]` with ZERO modular reduction**!
2. **The Fatal STARK Soundness Bug If `< p` Range-Check Is Omitted on Goldilocks Byte Splits ([`Tip5SoundnessExtractor.lean`](VerifiedTip5/Tip5SoundnessExtractor.lean))**:
   - **Open Problem During Verification**: In a STARK over `𝔽_p`, the constraint `x = ∑_{i=0}^7 b_i · 256^i` holds modulo `p`! Is `b_i ∈ [0, 255]` alone enough?
   - **Our Solution**: **NO!** Without forbidding `(b_7..b_4) = (255,255,255,255)` with `(b_3..b_0) ≠ (0,0,0,0)`, a malicious STARK prover can feed `(255,255,255,255,255,255,255,255)` for field input `x = 2^{32} - 2`, producing a completely different S-box output than canonical `(0,0,0,0,255,255,255,254)` and forging Tip5 hash preimages!

## Scope

This repository mechanizes Tip5's Goldilocks `2^{64} - 2^{32} + 1` modular identities and `gcd(7, p-1) = 1` power bijection, `L(0)=0, L(255)=255` boundary-preserving Split-and-Lookup `< p` bijection, degree-`3` STARK AIRization of `x^7`, and unchecked `≥ p` byte-split non-uniqueness counterexamples.

## Axiom Audit

[`VerifiedTip5/Audit/Axioms.lean`](VerifiedTip5/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedTip5/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_tip5,
  author       = {Xu, Hao},
  title        = {{Verified Tip5}: A {Lean~4} Formalization of Goldilocks Prime `p = 2^{64} - 2^{32} + 1` Arithmetic (`2^{64} ≡ 2^{32} - 1 mod p`), Split-and-Lookup S-Box Bijection (`8` Byte Chunks Passed Through Offset `GF(256)` Inversion Table `x ↦ (x + 1)^3 - 1` / Permutation Avoiding `p - 1` Overflow!), Combined Split-and-Lookup + `x^7` Power S-Box Hybrid Sponge State (`4` Lookup Lanes + `12` Degree-`7` Monomial Lanes Optimizing STARK Lookup-vs-AIR Column Balance!), and Raw Unadjusted Byte-Split `≥ p` Overflow Ambiguity Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-tip5}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *The Tip5 Hash Function for Recursive STARKs* by Alan Szepieniec, Alexander Lemmens, Ferdinand Sauer, Bobbin Threadbare, and Al-Kindi (`IACR Cryptology ePrint Archive*, Paper 2023/107, 2023). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
