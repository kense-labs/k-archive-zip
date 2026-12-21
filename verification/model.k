import std;
import archive_zip from "..";
import os;

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var data: u8[49] = [0; 49];
    data[0] = 80;
    data[1] = 75;
    data[2] = 3;
    data[3] = 4;
    data[4] = 20;
    data[12] = 33;
    data[14] = 133;
    data[15] = 17;
    data[16] = 74;
    data[17] = 13;
    data[18] = 11;
    data[22] = 11;
    data[26] = 8;
    data[30] = 100;
    data[31] = 105;
    data[32] = 114;
    data[33] = 47;
    data[34] = 100;
    data[35] = 97;
    data[36] = 116;
    data[37] = 97;
    data[38] = 104;
    data[39] = 101;
    data[40] = 108;
    data[41] = 108;
    data[42] = 111;
    data[43] = 32;
    data[44] = 119;
    data[45] = 111;
    data[46] = 114;
    data[47] = 108;
    data[48] = 100;
    for i in 48 { let n = if i < 24 { 49 } else { 48 }; var out: u8[>..] = [];
        let ok = archive_zip::open_member(data[..n], "dir/data", i % 24, out);
        law(i, i >= 11 && i < 24, ok, if ok { out[..] == "hello world" } else { out.len == 0 }); }
    // Info-ZIP zip -X -q - snapshot | cat, 36 bytes of text.
    let fixture = "\x50\x4b\x03\x04\x14\x00\x08\x00\x08\x00\xae\x19\x8d\x5d\x00\x00\x00\x00\x00\x00\x00\x00\x24\x00\x00\x00\x08\x00\x00\x00\x73\x6e\x61\x70\x73\x68\x6f\x74\xcb\x48\xcd\xc9\xc9\x57\x28\xcf\x2f\xca\x49\x51\xc8\xc0\xce\x56\x04\x00\x50\x4b\x07\x08\x29\xd7\xd7\xc2\x12\x00\x00\x00\x24\x00\x00\x00\x50\x4b\x01\x02\x1e\x03\x14\x00\x08\x00\x08\x00\xae\x19\x8d\x5d\x29\xd7\xd7\xc2\x12\x00\x00\x00\x24\x00\x00\x00\x08\x00\x00\x00\x00\x00\x00\x00\x01\x00\x00\x00\xa4\x81\x00\x00\x00\x00\x73\x6e\x61\x70\x73\x68\x6f\x74\x50\x4b\x05\x06\x00\x00\x00\x00\x01\x00\x01\x00\x36\x00\x00\x00\x48\x00\x00\x00\x00\x00";
    let payload = "hello world hello world hello world!";
    var index = 48;
    var no_sig = str(fixture[..56]); no_sig.append(fixture[60..]); no_sig[138] = 68;
    var plain_out = str(""); var member = archive_zip::Member { .. };
    assert(archive_zip::unpack_single(no_sig, 36, plain_out, member) && plain_out[..] == payload);
    for n in 149 {
        var out = str("prior"); var info = archive_zip::Member { size: 99, .. };
        let ok = archive_zip::unpack_single(fixture[..n], 36, out, info);
        let post = if n == 148 { info.descriptor && info.name == "snapshot" && info.packed == 18 && info.size == 36 && out[..] == payload } else { info.size == 99 && out[..] == "prior" };
        law(index, n == 148, ok, post); index += 1;
    }
    for flags in 512 {
        var data = str(fixture);
        if (flags & 1) != 0 { data[30] = 47; data[118] = 47; }
        if (flags & 2) != 0 { data[31] ^= 1; }
        if (flags & 4) != 0 { data[6] |= 1; data[80] |= 1; }
        if (flags & 8) != 0 { data[64] += 1; }
        if (flags & 16) != 0 { data[60] ^= 1; data[88] ^= 1; }
        if (flags & 32) != 0 { data[136] = 2; }
        if (flags & 64) != 0 { data[142] += 1; }
        if (flags & 128) != 0 { data[40] ^= 1; }
        var info = archive_zip::Member { name: "keep", .. }; var out = str("prev");
        let ok = archive_zip::unpack_single(data, if (flags & 256) != 0 { 35 } else { 36 }, out, info);
        let post = if flags == 0 { out[..] == payload && info.name == "snapshot" } else { out[..] == "prev" && info.name == "keep" };
        law(index, flags == 0, ok, post); index += 1;
    }
    var pdata = str("");
    for pattern in 3 {
        pdata.clear();
        for j in 32770 { pdata.push(if pattern == 0 { 0 } else if pattern == 1 { (j % 251) as u8 } else { ((j * 7919 + j * j * 17) >> 7) as! u8 }); }
        for size in [0, 1, 2, 3, 4, 7, 8, 9, 10, 11, 12, 13, 15, 16, 17, 31, 32, 33, 63, 64, 65, 127, 128, 129, 143, 144, 145, 255, 256, 257, 258, 259, 260, 511, 512, 513, 1024, 32767, 32768, 32769, 32770] {
            let plain = pdata[..size]; var reference = str("");
            assert(archive_zip::pack_single("s", plain, 76000000, reference));
            for margin in [-1, 0, 1] {
                var archive = str("old"); let ok = archive_zip::pack_single("s", plain, reference.len + margin, archive);
                var restored = str("prior"); var info = archive_zip::Member { .. };
                var post = archive[..] == "old";
                if margin >= 0 {
                    post = archive[..] == reference[..] && archive_zip::unpack_single(archive, size, restored, info) && restored[..] == plain && info.size == size && info.packed + 116 == archive.len;
                }
                law(index, margin >= 0, ok, post); index += 1;
            }
        }
    }
    var sp = str("");
    let ps_ok = archive_zip::pack_stored("raw.bin", "hello zip", 256, sp);
    var sp_out = str(""); var sp_m = archive_zip::Member { .. };
    let us_ok = archive_zip::unpack_single(sp, 64, sp_out, sp_m);
    let hm_ok = archive_zip::has_member(sp, "raw.bin") && !archive_zip::has_member(sp, "missing");
    var listed: archive_zip::Member[>..] = [];
    let lm_ok = archive_zip::list_members(sp, listed);
    law(index, true, ps_ok && us_ok && hm_ok && lm_ok, sp_m.method == 0 && sp_out[..] == "hello zip" && listed.len == 1);
}
