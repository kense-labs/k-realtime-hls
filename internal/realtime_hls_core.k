namespace realtime_hls_core;
import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn starts_with(s: const u8[:], p: const u8[:]) -> bool {
    if p.len > s.len { return false; }
    for i in p.len { if s[i] != p[i] { return false; } }
    return true;
}

// Parse positive integer prefix before ',' or '.' or end.
inline fn parse_int_prefix(s: const u8[:]) -> i64 {
    if s.len == 0 { return -1; }
    var v:      i64 = 0;
    var digits: i64 = 0;
    for i in s.len {
        let c = s[i];
        if c == 44 || c == 46 { break; }
        if c < 48 || c > 57 { return -1; }
        v = v * 10 + (c - 48) as i64;
        if v > 100000 { return -1; }
        digits += 1;
    }
    return if digits > 0 { v } else { -1 };
}
