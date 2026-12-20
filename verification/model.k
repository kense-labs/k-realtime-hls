import std;
import realtime_hls from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let cases = [
        "#EXTM3U\n#EXT-X-TARGETDURATION:6\n#EXTINF:4,\na.ts\n#EXT-X-ENDLIST",
        "#EXTM3U\n#EXT-X-TARGETDURATION:6\n#EXTINF:6,\na.ts",
        "#EXTM3U\n#EXT-X-TARGETDURATION:6\n#EXTINF:7,\na.ts",
        "#EXTM3U\n#EXTINF:4,\na.ts",
        "#EXTM3U\n#EXT-X-TARGETDURATION:0\n#EXTINF:1,\na.ts",
        "not_m3u8",
    ];
    let exp_ok = [true, true, false, false, false, false];
    let durs = [4, 6, 0, 0, 0, 0];
    for i in 6 {
        let r = realtime_hls::parse_playlist(cases[i]);
        let post = if exp_ok[i] {
            r.rc == 0 && r.segments == 1 && r.total_duration == durs[i] && r.is_vod == (i == 0)
        } else {
            r.rc != 0 && r.segments == 0
        };
        law(i, exp_ok[i], r.ok, post);
    }
}
