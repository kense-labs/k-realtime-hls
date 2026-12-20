import std;
import realtime_hls from "..";

fn main() {
    // 01: valid VOD playlist with segment duration == target_duration
    let vod = "#EXTM3U\n#EXT-X-TARGETDURATION:6\n#EXTINF:6,\na.ts\n#EXTINF:4,\nb.ts\n#EXT-X-ENDLIST";
    let r1 = realtime_hls::parse_playlist(vod);
    assert(r1.ok && r1.target_duration == 6 && r1.segments == 2 && r1.total_duration == 10 && r1.is_vod);

    // 02: diagnostics for missing header, missing target duration, segment > target
    let e1 = realtime_hls::parse_playlist("#EXT-X-TARGETDURATION:6\n#EXTINF:4,\na.ts");
    assert(!e1.ok && e1.rc == 1 && realtime_hls::hls_diagnostic(e1.rc) == "missing_extm3u_header");
    let e2 = realtime_hls::parse_playlist("#EXTM3U\n#EXTINF:4,\na.ts");
    assert(!e2.ok && e2.rc == 2 && realtime_hls::hls_diagnostic(e2.rc) == "missing_or_invalid_target_duration");
    let e3 = realtime_hls::parse_playlist("#EXTM3U\n#EXT-X-TARGETDURATION:6\n#EXTINF:7,\na.ts");
    assert(!e3.ok && e3.rc == 3 && realtime_hls::hls_diagnostic(e3.rc) == "segment_exceeds_target_duration");

    // 03: live playlist (no ENDLIST)
    let live = "#EXTM3U\n#EXT-X-TARGETDURATION:4\n#EXTINF:4,\n1.ts";
    let r2 = realtime_hls::parse_playlist(live);
    assert(r2.ok && !r2.is_vod && r2.segments == 1);
    // diagnostic coverage
    assert(realtime_hls::hls_diagnostic(0) == "ok");
    assert(realtime_hls::hls_diagnostic(1) == "missing_extm3u_header");
    assert(realtime_hls::hls_diagnostic(2) == "missing_or_invalid_target_duration");
    assert(realtime_hls::hls_diagnostic(3) == "segment_exceeds_target_duration");
    assert(realtime_hls::hls_diagnostic(99) == "unknown_hls_error");
    assert(realtime_hls::hls_diagnostic(-1) == "unknown_hls_error");
    // edge coverage
    let e4 = realtime_hls::parse_playlist("#EXTM3U\n#EXT-X-ENDLIST");
    assert(!e4.ok && e4.rc == 2);
    print("E2E OK");
}
