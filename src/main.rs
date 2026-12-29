use std::env;
use std::error::Error;

use bitcoin_sats_btu::{sats_per_barrel, sats_per_btu, sats_per_usd};

fn main() -> Result<(), Box<dyn Error>> {
    let args: Vec<String> = env::args().collect();
    if args.len() != 3 {
        eprintln!("Usage: {} <BTCUSD> <USD_PER_BARREL>", args[0]);
        std::process::exit(2);
    }

    let btc_usd: f64 = args[1].parse()?;
    let usd_per_barrel: f64 = args[2].parse()?;

    if !btc_usd.is_finite() || btc_usd <= 0.0 {
        return Err("BTCUSD must be a positive, finite number".into());
    }
    if !usd_per_barrel.is_finite() {
        return Err("USD_PER_BARREL must be a finite number".into());
    }

    println!("SATS_PER_USD: {:.0}", sats_per_usd(btc_usd));
    println!(
        "SATS_PER_BARREL: {:.0}",
        sats_per_barrel(btc_usd, usd_per_barrel)
    );
    println!("SAT_PER_BTU: {:.10}", sats_per_btu(btc_usd, usd_per_barrel));

    Ok(())
}
