pub const SATS_PER_BTC: f64 = 100_000_000.0;
pub const BTU_PER_BARREL: f64 = 5_691_000.0;

/// Return the number of satoshis per US dollar, rounded up.
pub fn sats_per_usd(btc_usd: f64) -> f64 {
    (SATS_PER_BTC / btc_usd).ceil()
}

/// Return the number of satoshis per barrel of crude oil, rounded up.
pub fn sats_per_barrel(btc_usd: f64, usd_per_barrel: f64) -> f64 {
    (usd_per_barrel * SATS_PER_BTC / btc_usd).ceil()
}

/// Return the number of satoshis per Btu of crude oil.
pub fn sats_per_btu(btc_usd: f64, usd_per_barrel: f64) -> f64 {
    sats_per_barrel(btc_usd, usd_per_barrel) / BTU_PER_BARREL
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn converts_one_dollar_to_sats() {
        assert_eq!(sats_per_usd(100_000.0), 1_000.0);
    }

    #[test]
    fn converts_barrels_without_btc_price_scaling_error() {
        assert_eq!(sats_per_barrel(100_000.0, 60.0), 60_000.0);
        assert_eq!(sats_per_barrel(50_000.0, 60.0), 120_000.0);
    }

    #[test]
    fn rounds_fractional_barrel_sats_up() {
        assert_eq!(sats_per_barrel(30_000.0, 1.0), 3_334.0);
    }

    #[test]
    fn converts_barrels_to_btu() {
        let expected = 60_000.0 / BTU_PER_BARREL;
        assert!((sats_per_btu(100_000.0, 60.0) - expected).abs() < f64::EPSILON);
    }
}
