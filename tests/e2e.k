import std;
import num_fixed from "..";
fn main() {
    var p = num_fixed::Product { .. }; let hi = 9223372036854775807; let lo = -hi - 1;
    assert(num_fixed::fixed_mul(hi, hi, 63, false, p) == 0 && p.units == hi - 1 && p.inexact);
    assert(num_fixed::fixed_mul(lo, lo, 63, false, p) == 2 && p.units == hi - 1);
    assert(num_fixed::fixed_mul(lo, 1, 0, true, p) == 0 && p.units == lo);
    assert(num_fixed::fixed_mul(-3, 1, 1, false, p) == 0 && p.units == -2);
    assert(num_fixed::fixed_mul(-5, 1, 1, false, p) == 0 && p.units == -2);
    assert(num_fixed::fixed_diagnostic(num_fixed::fixed_mul(1, 1, 63, true, p)) == "inexact" && p.units == -2);
    assert(num_fixed::fixed_mul(1, 1, -1, false, p) == 1 && num_fixed::fixed_mul(1, 1, 64, false, p) == 1);
    var q = num_fixed::Product { .. }; assert(num_fixed::fixed_mul(hi, hi, 63, false, q) == 0 && q.units == hi - 1 && p.units == -2);
    assert(num_fixed::fixed_from_int(5, 4, q) == 0 && q.units == 80 && q.fraction_bits == 4);
    assert(num_fixed::fixed_add(80, 16, 4, q) == 0 && q.units == 96);
    assert(num_fixed::fixed_sub(96, 16, 4, q) == 0 && q.units == 80);
    assert(num_fixed::fixed_rescale(88, 4, 3, true, q) == 0 && q.units == 44 && !q.inexact);
    assert(num_fixed::fixed_rescale(89, 4, 3, true, q) == 3);
    var iv: i64 = 0; assert(num_fixed::fixed_to_int(80, 4, true, iv) == 0 && iv == 5);
    print("E2E OK");
}
