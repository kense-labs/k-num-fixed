namespace num_fixed;
import std;
struct Product { units: i64 = 0, fraction_bits: i64 = 0, inexact: bool = false }
inline fn fixed_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid scale"; } if rc == 2 { return "overflow"; } return "inexact"; }
inline fn magnitude(n: i64) -> u64 {
    if n >= 0 { return n as u64; } let x = -(n + 1); return (x as u64) + 1;
}
// Both operands and the result share the same binary scale. Keep the full 128-bit product.
inline fn fixed_mul(a: i64, b: i64, bits: i64, exact: bool, out: Product&) -> i64 {
    if bits < 0 || bits > 63 { return 1; }
    let x = magnitude(a); let y = magnitude(b); let minus = (a < 0) != (b < 0);
    var limbs: u64[8] = [0; 8];
    for i in 4 { for j in 4 { limbs[i + j] += ((x >> (16 * i)) & 65535) * ((y >> (16 * j)) & 65535); } }
    for i in 7 { limbs[i + 1] += limbs[i] >> 16; limbs[i] &= 65535; }
    var low: u64 = 0; var high: u64 = 0;
    for i in 4 { low |= limbs[i] << (16 * i); high |= limbs[i + 4] << (16 * i); }
    var sticky = false; var halfway = false;
    if bits > 0 {
        let half_bit: u64 = 1 << (bits - 1);
        sticky = (low & (half_bit - 1)) != 0;
        halfway = (low & half_bit) != 0;
        low = (low >> bits) | (high << (64 - bits));
        high = high >> bits;
    }
    let maxval: u64 = 9223372036854775807; let bound = if minus { maxval + 1 } else { maxval };
    if high != 0 || low > bound { return 2; }
    if halfway && (sticky || (low & 1) != 0) { if low == bound { return 2; } low += 1; }
    if exact && (sticky || halfway) { return 3; }
    var result = 0; if low > maxval { result = -9223372036854775807 - 1; } else { result = low as i64; if minus { result = -result; } }
    out.units = result; out.fraction_bits = bits; out.inexact = sticky || halfway; return 0;
}
