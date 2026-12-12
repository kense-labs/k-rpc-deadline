import std;
import rpc_deadline from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var n = 0;
    for time in 9 { for cap in 5 { for reserve in 4 { for mode in 3 {
        var d = rpc_deadline::Deadline { 8, 2, mode == 1, mode == 2 }; var header = str("old");
        let rc = rpc_deadline::forward_deadline(d, time, cap, reserve, header);
        let want = mode == 0 && time >= 2 && cap > 0 && time + reserve < 8;
        var expected = 0; for amount in 1..6 { if amount <= cap && amount + time + reserve <= 8 { expected = amount; } }
        var post = d.until == 8 && (if want { header[..] == str(expected, "n") && d.last == time } else { header[..] == "old" && d.last == 2 });
        var out = str(""); let delivered = rpc_deadline::deliver(d, time, "x", out);
        let allowed = mode == 0 && time >= 2 && time < 8;
        post = post && (delivered == 0) == allowed && out.len == (if allowed { 1 } else { 0 });
        law(n, want, rc == 0, post); n += 1;
    } } } }
    let budgets = [99999999, 100000000, 99999999999, 100000000000, 99999999999999, 100000000000000, 99999999999999999, 100000000000000000, 5999999999999999999, 6000000000000000000];
    let wire = ["99999999n", "100000u", "99999999u", "100000m", "99999999m", "100000S", "99999999S", "1666666M", "99999999M", "1666666H"];
    for j in 10 {
        var d = rpc_deadline::Deadline { budgets[j], 0, false, false }; var h = str("");
        let rc = rpc_deadline::forward_deadline(d, 0, budgets[j], 0, h);
        var child = rpc_deadline::Deadline { .. }; let parsed = rpc_deadline::begin(h, 0, child);
        law(n, true, rc == 0, h[..] == wire[j] && parsed == 0 && child.until <= budgets[j]); n += 1;
    }
}
