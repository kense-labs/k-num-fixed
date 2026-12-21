namespace num_fixed;
import std;

struct Product { units: i64 = 0, fraction_bits: i64 = 0, inexact: bool = false }

inline fn fixed_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid scale"; }
    if rc == 2 { return "overflow"; }
    return "inexact";
}

inline fn magnitude(n: i64) -> u64 {
    if n >= 0 { return n as! u64; }
    return 0 - (n as! u64);
}

// Both operands and the result share the same binary scale. Keep the full 128-bit product.
inline fn fixed_mul(a: i64, b: i64, bits: i64, exact: bool, out: Product&) -> i64 {
    if bits < 0 || bits > 63 { return 1; }
    let x = magnitude(a); let y = magnitude(b); let minus = (a < 0) != (b < 0);
    let mask32: u64 = 0xFFFFFFFF;
    let x_lo = x & mask32; let x_hi = x >> 32;
    let y_lo = y & mask32; let y_hi = y >> 32;
    let p0 = x_lo * y_lo;
    let p1 = x_lo * y_hi;
    let p2 = x_hi * y_lo;
    let p3 = x_hi * y_hi;
    let mid = (p0 >> 32) + (p1 & mask32) + (p2 & mask32);
    var low: u64 = (p0 & mask32) | (mid << 32);
    var high: u64 = p3 + (p1 >> 32) + (p2 >> 32) + (mid >> 32);
    var sticky = false; var halfway = false;
    if bits > 0 {
        let half_bit: u64 = (1 as! u64) << ((bits - 1) as! u64);
        sticky = (low & (half_bit - 1)) != 0;
        halfway = (low & half_bit) != 0;
        low = (low >> (bits as! u64)) | (high << ((64 - bits) as! u64));
        high = high >> (bits as! u64);
    }
    let maxval: u64 = 9223372036854775807; let bound = if minus { maxval + 1 } else { maxval };
    if high != 0 || low > bound { return 2; }
    if halfway && (sticky || (low & 1) != 0) { if low == bound { return 2; } low += 1; }
    if exact && (sticky || halfway) { return 3; }
    let result = if minus { (0 - low) as! i64 } else { low as! i64 };
    out.units = result; out.fraction_bits = bits; out.inexact = sticky || halfway; return 0;
}

inline fn fixed_add(a: i64, b: i64, bits: i64, out: Product&) -> i64 {
    if bits < 0 || bits > 63 { return 1; }
    let hi = 9223372036854775807; let lo = -hi - 1;
    if (b > 0 && a > hi - b) || (b < 0 && a < lo - b) { return 2; }
    out.units = a + b; out.fraction_bits = bits; out.inexact = false; return 0;
}

inline fn fixed_sub(a: i64, b: i64, bits: i64, out: Product&) -> i64 {
    if bits < 0 || bits > 63 { return 1; }
    let hi = 9223372036854775807; let lo = -hi - 1;
    if (b > 0 && a < lo + b) || (b < 0 && a > hi + b) { return 2; }
    out.units = a - b; out.fraction_bits = bits; out.inexact = false; return 0;
}

inline fn fixed_rescale(a: i64, from_bits: i64, to_bits: i64, exact: bool, out: Product&) -> i64 {
    if from_bits < 0 || from_bits > 63 || to_bits < 0 || to_bits > 63 { return 1; }
    if from_bits == to_bits { out.units = a; out.fraction_bits = to_bits; out.inexact = false; return 0; }
    let minus = a < 0;
    let mag = magnitude(a);
    let maxval: u64 = 9223372036854775807; let bound = if minus { maxval + 1 } else { maxval };
    if to_bits > from_bits {
        let shift = (to_bits - from_bits) as! u64;
        if mag > (bound >> shift) { return 2; }
        let shifted = mag << shift;
        out.units = if minus { (0 - shifted) as! i64 } else { shifted as! i64 };
        out.fraction_bits = to_bits; out.inexact = false; return 0;
    }
    let shift = (from_bits - to_bits) as! u64;
    let half_bit: u64 = (1 as! u64) << (shift - 1);
    let sticky = (mag & (half_bit - 1)) != 0;
    let halfway = (mag & half_bit) != 0;
    var q = mag >> shift;
    if halfway && (sticky || (q & 1) != 0) { if q == bound { return 2; } q += 1; }
    if exact && (sticky || halfway) { return 3; }
    out.units = if minus { (0 - q) as! i64 } else { q as! i64 };
    out.fraction_bits = to_bits; out.inexact = sticky || halfway; return 0;
}

inline fn fixed_from_int(v: i64, bits: i64, out: Product&) -> i64 {
    return fixed_rescale(v, 0, bits, true, out);
}

inline fn fixed_to_int(a: i64, bits: i64, exact: bool, out: i64&) -> i64 {
    var p = Product { .. };
    let rc = fixed_rescale(a, bits, 0, exact, p);
    if rc != 0 { return rc; }
    out = p.units; return 0;
}
