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
    // Stored single ZIP with extra field (no descriptor), plus stored-loop not-found and mixed stored+dynamic deflate.
    let z_stored = "\x50\x4b\x03\x04\x14\x00\x00\x00\x00\x00\x00\x00\x00\x00\x86\xa6\x10\x36\x05\x00\x00\x00\x05\x00\x00\x00\x06\x00\x04\x00\x6f\x6b\x2e\x74\x78\x74\x55\x54\x00\x00\x68\x65\x6c\x6c\x6f\x50\x4b\x01\x02\x14\x00\x14\x00\x00\x00\x00\x00\x00\x00\x00\x00\x86\xa6\x10\x36\x05\x00\x00\x00\x05\x00\x00\x00\x06\x00\x04\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x6f\x6b\x2e\x74\x78\x74\x55\x54\x00\x00\x50\x4b\x05\x06\x00\x00\x00\x00\x01\x00\x01\x00\x38\x00\x00\x00\x2d\x00\x00\x00\x00\x00";
    var zs_out = str(""); var zs_m = archive_zip::Member { .. };
    assert(archive_zip::unpack_single(z_stored, 64, zs_out, zs_m) && zs_out[..] == "hello" && zs_m.method == 0);
    var z_bad_crc = str(z_stored); z_bad_crc[14] ^= 1;
    assert(!archive_zip::unpack_single(z_bad_crc, 64, zs_out, zs_m));
    let z_trunc = "\x50\x4b\x03\x04\x14\x00\x00\x00\x08\x00\x00\x00\x00\x00\x43\xbe\xb7\xe8\x01\x00\x00\x00\x01\x00\x00\x00\x05\x00\x00\x00\x74\x2e\x62\x69\x6e\x03\x50\x4b\x01\x02\x14\x00\x14\x00\x00\x00\x08\x00\x00\x00\x00\x00\x43\xbe\xb7\xe8\x01\x00\x00\x00\x01\x00\x00\x00\x05\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x74\x2e\x62\x69\x6e\x50\x4b\x05\x06\x00\x00\x00\x00\x01\x00\x01\x00\x33\x00\x00\x00\x24\x00\x00\x00\x00\x00";
    assert(!archive_zip::unpack_single(z_trunc, 64, zs_out, zs_m));
    assert(!archive_zip::open_member(z_stored[..45], "missing", 64, zs_out));
    let z_mix = "\x50\x4b\x03\x04\x14\x00\x00\x00\x08\x00\x00\x00\x00\x00\x13\x4f\xa3\x33\x96\x00\x00\x00\x9a\x04\x00\x00\x07\x00\x00\x00\x6d\x69\x78\x2e\x62\x69\x6e\x00\x02\x00\xfd\xff\x48\x49\x85\x92\x41\x0e\x80\x20\x0c\x04\xfb\x35\x04\xc4\x27\x01\xea\xff\x00\x3f\xe5\xc9\x44\x86\xc3\xa6\x21\x5c\xf6\xd0\xee\x8c\xb9\xcd\x87\xb8\xa7\xe3\xfb\xf3\x39\x4f\xeb\xe3\xf9\x3f\x43\xde\x95\x6b\x1e\xe4\x9b\x21\xbf\xd5\x7b\x1e\xe4\xbb\x21\xef\xb1\x51\x46\x7e\x18\xf2\x01\x1b\x95\xe5\x06\xe4\x23\x36\xaa\xcb\x0d\xc8\xef\x6c\x69\xb9\x01\xf9\xc4\x96\x96\x1b\xc8\x81\x2d\x49\x0e\x6c\x49\x72\x60\x4b\x92\x03\x5b\x92\x1c\xa4\x4b\xe4\x20\x5d\x22\x07\xe9\x12\x39\x48\x97\xc8\x41\xba\x44\x0e\xd2\x25\x72\x90\x2e\x91\x83\x74\x89\x1c\xa4\x4b\xe4\x20\x5d\x22\x07\xe9\x12\x39\x28\x97\x5e\x50\x4b\x01\x02\x14\x00\x14\x00\x00\x00\x08\x00\x00\x00\x00\x00\x13\x4f\xa3\x33\x96\x00\x00\x00\x9a\x04\x00\x00\x07\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x6d\x69\x78\x2e\x62\x69\x6e\x50\x4b\x05\x06\x00\x00\x00\x00\x01\x00\x01\x00\x35\x00\x00\x00\xbb\x00\x00\x00\x00\x00";
    var zm_out = str(""); var zm_m = archive_zip::Member { .. };
    assert(archive_zip::unpack_single(z_mix, 2048, zm_out, zm_m) && zm_out.len == 1178 && zm_out[..2] == "HI");
    var z_bad_def = str(z_mix); z_bad_def[44] ^= 0xff;
    assert(!archive_zip::unpack_single(z_bad_def, 2048, zm_out, zm_m));
    // Test pack_stored, list_members, and has_member
    var sp = str("");
    assert(archive_zip::pack_stored("raw.bin", "stored payload", 256, sp));
    var sp_out = str(""); var sp_m = archive_zip::Member { .. };
    assert(archive_zip::unpack_single(sp, 64, sp_out, sp_m) && sp_out[..] == "stored payload" && sp_m.method == 0);
    assert(archive_zip::has_member(sp, "raw.bin") && !archive_zip::has_member(sp, "other.bin"));
    var listed: archive_zip::Member[>..] = [];
    assert(archive_zip::list_members(sp, listed) && listed.len == 1 && listed[0].name == "raw.bin");
    assert(archive_zip::list_members(multi, listed) && listed.len >= 2);
    assert(archive_zip::has_member(multi, "dir/data") && !archive_zip::has_member(multi, "nope"));
}
