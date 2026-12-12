import std;
import archive_zip from "..";
import os;

fn main() {
    var b: u8[>..] = []; assert(read_file("tests/fixture.zip", b));

    var out: u8[>..] = []; assert(archive_zip::open_member(b, "empty", 0, out));
    assert(archive_zip::open_member(b, "dir/data", 11, out) && out[..] == "hello world");
    assert(!archive_zip::open_member(b, "../outside", 3, out));
    b[83] ^= 1; assert(!archive_zip::open_member(b, "dir/data", 11, out) && out.len == 11);
    print("E2E OK");
}
