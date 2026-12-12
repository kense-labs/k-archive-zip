namespace archive_zip;

import std;

fn safe(name: const u8[:]) -> bool {
    if name.len == 0 || name[0] == '/' || contains(name, 92) || contains(name, 0) || contains(name, 58) { return false; }
    for part in split(name, '/') { if part == ".." || part == "." || part.len == 0 { return false; } }
    return !ends_with(name, "/");
}

fn update(previous: u32, s: const u8[:]) -> u32 {
    var state: u32 = previous ^ 0xffffffff;
    for c in s { state ^= c as u32; for j in 8 { if (state & 1) != 0 { state = (state >> 1) ^ 0xedb88320; } else { state >>= 1; } } }
    return state ^ 0xffffffff;
}
fn checksum(s: const u8[:]) -> u32 { return update(0, s); }
fn verify(s: const u8[:], value: u32) -> bool { return checksum(s) == value; }

fn little(b: const u8[:], at: i64, n: i64) -> i64 {
    var x = 0; for j in n { x = x * 256 + b[at + n - j - 1] as i64; } return x;
}
fn zip_diagnostic(name: const u8[:]) -> u8[>..] { return str("unsupported or invalid ZIP member ", name); }
fn open_member(data: const u8[:], name: const u8[:], budget: i64, out: u8[>..]&) -> bool {
    if !safe(name) { return false; }
    var p = 0;
    while p <= data.len - 30 {
        if little(data, p, 4) != 0x04034b50 { return false; }
        let flags = little(data, p + 6, 2); if flags != 0 && flags != 2048 { return false; }
        let length = little(data, p + 18, 4); let n = little(data, p + 26, 2);
        let start = p + 30 + n + little(data, p + 28, 2); let end = start + length;
        if end > data.len { return false; }
        if data[p + 30..p + 30 + n] == name {
            if length > budget || little(data, p + 8, 2) != 0 || little(data, p + 22, 4) != length { return false; }
            let bytes = data[start..end];
            if checksum(bytes) != little(data, p + 14, 4) { return false; }
            out.append(bytes); return true; }
        p = end;
    }
    return false;
}
