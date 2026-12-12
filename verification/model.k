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
}
