namespace rpc_deadline;
import std;
struct Deadline { until: i64 = 0, last: i64 = 0, canceled: bool = false, delivered: bool = false }
inline fn deadline_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid timeout"; } if rc == 2 { return "clock moved backward"; } if rc == 3 { return "canceled"; } if rc == 4 { return "deadline exceeded"; } return "already delivered";
}
inline fn scale(unit: u8) -> i64 {
    if unit == 110 { return 1; } if unit == 117 { return 1000; } if unit == 109 { return 1000000; }
    if unit == 83 { return 1000000000; } if unit == 77 { return 60000000000; } if unit == 72 { return 3600000000000; } return 0;
}
inline fn begin(timeout: const u8[:], now: i64, out: Deadline&) -> i64 {
    if now < 0 || timeout.len < 2 || timeout.len > 9 { return 1; }
    var number = 0; for c in timeout[0..timeout.len - 1] { if c < 48 || c > 57 { return 1; } number = number * 10 + c - 48; }
    let multiplier = scale(timeout[timeout.len - 1]);
    if multiplier == 0 || number == 0 || number > (9223372036854775807 - now) / multiplier { return 1; }
    out = Deadline { now + number * multiplier, now, false, false }; return 0;
}
inline fn status(d: const Deadline&, now: i64) -> i64 {
    if d.delivered { return 5; } if d.canceled { return 3; } if now < d.last || now < 0 { return 2; } if now >= d.until { return 4; } return 0;
}
// Round down to keep a forwarded timeout within both the caller budget and local cap.
inline fn forward_deadline(d: Deadline&, now: i64, cap_ns: i64, reserve_ns: i64, header: u8[>..]&) -> i64 {
    let rc = status(d, now); if rc != 0 { return rc; }
    if cap_ns <= 0 || reserve_ns < 0 { return 1; }
    let remaining = d.until - now; if remaining <= reserve_ns { return 4; }
    let budget = if cap_ns < remaining - reserve_ns { cap_ns } else { remaining - reserve_ns };
    for unit in "numSM" {
        let number = budget / scale(unit);
        if number > 0 && number <= 99999999 {
            let digits = str(number); header.clear(); header.append(digits); header.push(unit); d.last = now; return 0;
        }
    }
    let digits = str(budget / 3600000000000); header.clear(); header.append(digits); header.push(72); d.last = now; return 0;
}
inline fn cancel(d: Deadline&) -> bool {
    if d.canceled || d.delivered { return false; } d.canceled = true; return true;
}
inline fn deliver(d: Deadline&, now: i64, payload: const u8[:], out: u8[>..]&) -> i64 {
    let rc = status(d, now); if rc != 0 { return rc; }
    out.append(payload); d.delivered = true; d.last = now; return 0;
}
