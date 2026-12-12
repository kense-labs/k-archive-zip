import std;
import archive_zip from "..";
import os;

fn main() {
    var b: u8[>..] = []; assert(read_file("tests/fixture.zip", b));

    var out: u8[>..] = []; assert(archive_zip::open_member(b, "empty", 0, out));
    assert(archive_zip::open_member(b, "dir/data", 11, out) && out[..] == "hello world");
    assert(!archive_zip::open_member(b, "../outside", 3, out));
    b[83] ^= 1; assert(!archive_zip::open_member(b, "dir/data", 11, out) && out.len == 11);
    check_single();
    print("E2E OK");
}
fn check_single() {
    let path = str("test-", random_seed(), ".zip"); defer delete_file(path);
    var raw = str(""); for i in 131072 { raw.push(((i * 131 + 7) % 251) as u8); }
    var packed = str(""); assert(archive_zip::pack_single("快照-1", raw, raw.len, packed));
    assert(packed.len < raw.len / 4 && write_file_atomic(path, packed));
    var data = str(""); assert(read_file(path, data));
    var output = str("prior"); var info = archive_zip::Member { name: "prior", .. };
    assert(!archive_zip::unpack_single(data, raw.len - 1, output, info) && output[..] == "prior" && info.name == "prior");
    assert(archive_zip::unpack_single(data, raw.len, output, info) && output[..] == raw[..] && info.name == "快照-1" && info.descriptor && info.method == 8);
    var again = str(""); assert(archive_zip::open_member(data, "快照-1", raw.len, again) && again[..] == raw[..]);
    assert(!archive_zip::open_member(data, "other", raw.len, again) && again.len == raw.len);
    data[info.payload + 1] ^= 1;
    assert(!archive_zip::unpack_single(data, raw.len, output, info) && output[..] == raw[..]);
    var multi = str(""); assert(read_file("tests/fixture.zip", multi) && !archive_zip::unpack_single(multi, raw.len, output, info));
    let paths = ["\xc0\x80", "\xed\xa0\x80", "\xf4\x90\x80\x80", "\xe2\x82", "", "..", "x/y", "x\\y", "x\0y", "a:b", "."];
    for name in paths { var keep = str("keep"); assert(!archive_zip::pack_single(name, "x", 999, keep) && keep[..] == "keep"); }
}
