import Std

/-!
# Exact Bitcoin satoshi/Btu conversion proofs

This is an exact rational-arithmetic specification. It deliberately makes no
claims about IEEE-754 floating-point behavior in the Rust implementation.
-/
namespace BitcoinSatsBtu

def satsPerBtc : Rat := 100000000
def btuPerBarrel : Rat := 5691000

/-- Satoshis per US dollar, rounded up. -/
def satsPerUsd (btcUsd : Rat) : Int :=
  (satsPerBtc / btcUsd).ceil

/-- Unrounded satoshis per barrel of crude oil. -/
def exactSatsPerBarrel (btcUsd usdPerBarrel : Rat) : Rat :=
  usdPerBarrel * satsPerBtc / btcUsd

/-- Satoshis per barrel of crude oil, rounded up. -/
def satsPerBarrel (btcUsd usdPerBarrel : Rat) : Int :=
  (exactSatsPerBarrel btcUsd usdPerBarrel).ceil

/-- Unrounded satoshis per Btu of crude oil. -/
def exactSatsPerBtu (btcUsd usdPerBarrel : Rat) : Rat :=
  exactSatsPerBarrel btcUsd usdPerBarrel / btuPerBarrel

/-- Rounded satoshis per barrel divided by the Btu content of one barrel. -/
def satsPerBtu (btcUsd usdPerBarrel : Rat) : Rat :=
  (satsPerBarrel btcUsd usdPerBarrel : Rat) / btuPerBarrel

/-- The exact conversion can use the combined BTC-price/Btu denominator. -/
theorem exactSatsPerBtu_identity (btcUsd usdPerBarrel : Rat) :
    exactSatsPerBtu btcUsd usdPerBarrel =
      usdPerBarrel * satsPerBtc / (btcUsd * btuPerBarrel) := by
  simp [exactSatsPerBtu, exactSatsPerBarrel, Rat.div_def, Rat.inv_mul_rev,
    Rat.mul_assoc, Rat.mul_comm]

/-- Rounding up never underestimates the exact barrel value. -/
theorem exact_le_satsPerBarrel (btcUsd usdPerBarrel : Rat) :
    exactSatsPerBarrel btcUsd usdPerBarrel ≤ (satsPerBarrel btcUsd usdPerBarrel : Rat) := by
  exact Rat.le_ceil

/-- Rounding up adds less than one satoshi to the barrel value. -/
theorem satsPerBarrel_lt_exact_add_one (btcUsd usdPerBarrel : Rat) :
    (satsPerBarrel btcUsd usdPerBarrel : Rat) < exactSatsPerBarrel btcUsd usdPerBarrel + 1 := by
  exact Rat.ceil_lt

theorem exactSatsPerBarrel_pos {btcUsd usdPerBarrel : Rat}
    (hBtc : 0 < btcUsd) (hOil : 0 < usdPerBarrel) :
    0 < exactSatsPerBarrel btcUsd usdPerBarrel := by
  apply (Rat.lt_div_iff hBtc).2
  simpa using Rat.mul_pos hOil (by decide : (0 : Rat) < satsPerBtc)

theorem satsPerBarrel_pos {btcUsd usdPerBarrel : Rat}
    (hBtc : 0 < btcUsd) (hOil : 0 < usdPerBarrel) :
    0 < satsPerBarrel btcUsd usdPerBarrel := by
  exact Rat.lt_ceil_iff.mpr (exactSatsPerBarrel_pos hBtc hOil)

theorem satsPerBtu_pos {btcUsd usdPerBarrel : Rat}
    (hBtc : 0 < btcUsd) (hOil : 0 < usdPerBarrel) :
    0 < satsPerBtu btcUsd usdPerBarrel := by
  have hRounded : (0 : Rat) < (satsPerBarrel btcUsd usdPerBarrel : Rat) := by
    exact_mod_cast satsPerBarrel_pos hBtc hOil
  apply (Rat.lt_div_iff (by decide : (0 : Rat) < btuPerBarrel)).2
  simpa using hRounded

/-- Regression vector: BTC = $100,000 and oil = $60/barrel. -/
theorem regression_btc_100000 : satsPerBarrel 100000 60 = 60000 := by
  native_decide

/-- Regression vector: BTC = $50,000 and oil = $60/barrel. -/
theorem regression_btc_50000 : satsPerBarrel 50000 60 = 120000 := by
  native_decide

/-- Fractional satoshis per barrel are rounded up. -/
theorem regression_rounding : satsPerBarrel 30000 1 = 3334 := by
  native_decide

end BitcoinSatsBtu
