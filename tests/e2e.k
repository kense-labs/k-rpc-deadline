import std;
import rpc_deadline from "..";
import net;
fn main() {
    var d = rpc_deadline::Deadline { .. };
    assert(rpc_deadline::begin("1H", 100, d) == 0 && d.until == 3600000000100);
    assert(rpc_deadline::begin("99999999H", 0, d) == 1 && d.until == 3600000000100);
    assert(rpc_deadline::begin("123456789n", 0, d) == 1 && rpc_deadline::begin("0u", 0, d) == 1);
    assert(rpc_deadline::begin("1n", 9223372036854775807, d) == 1);
    let l = net::listen_tcp("127.0.0.1", 0); assert(l > 0); defer net::close(l);
    for i in 3 {
        let fd = net::connect_tcp("127.0.0.1", net::local_port(l), 1000); assert(fd > 0); defer net::close(fd);
        let peer = net::accept(l, 1000); assert(peer > 0); defer net::close(peer);
        assert(net::set_timeout(peer, 1000, 1000) && net::set_timeout(fd, 1000, 1000));
        assert(rpc_deadline::begin("3S", 10, d) == 0);
        var header = str(""); assert(rpc_deadline::forward_deadline(d, 11, 3000000000, 0, header) == 0 && header[..] == "2999999u");
        assert(net::write_all(fd, header));
        var b = str(""); while b.len < header.len { assert(net::read(peer, b, 16) > 0); }
        var child = rpc_deadline::Deadline { .. }; assert(rpc_deadline::begin(b, 11, child) == 0 && child.until <= d.until);
        if i == 1 { assert(rpc_deadline::cancel(d)); }
        assert(net::write_all(peer, "ok")); var reply = str(""); while reply.len < 2 { assert(net::read(fd, reply, 2) > 0); }
        var out = str(""); let rc = rpc_deadline::deliver(d, if i == 2 { d.until } else { 12 }, reply, out);
        if i == 0 { assert(rc == 0 && out[..] == "ok" && rpc_deadline::deliver(d, 13, "again", out) == 5); }
        else { assert(out.len == 0 && rc == (if i == 1 { 3 } else { 4 })); }
    }
    var dh = rpc_deadline::Deadline { .. }; var hh = str("");
    assert(rpc_deadline::begin("2000000H", 0, dh) == 0 && rpc_deadline::forward_deadline(dh, 0, 9223372036854775807, 0, hh) == 0 && hh[..] == "2000000H");
    print("E2E OK");
}
