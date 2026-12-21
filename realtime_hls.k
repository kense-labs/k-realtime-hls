namespace realtime_hls;
import std;
import .internal.realtime_hls_core;

struct HlsPlaylist {
    ok:              bool = false,
    rc:              i64  = 0,
    target_duration: i64  = 0,
    segments:        i64  = 0,
    total_duration:  i64  = 0,
    is_vod:          bool = false,
}

fn hls_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "missing_extm3u_header"; }
    if rc == 2 { return "missing_or_invalid_target_duration"; }
    if rc == 3 { return "segment_exceeds_target_duration"; }
    return "unknown_hls_error";
}

fn parse_playlist(m3u8: const u8[:]) -> HlsPlaylist {
    if m3u8.len < 7 || !realtime_hls_core::starts_with(m3u8, "#EXTM3U") {
        return HlsPlaylist { ok: false, rc: 1, .. };
    }
    var target_dur: i64 = 0;
    var segs:       i64 = 0;
    var tot_dur:    i64 = 0;
    var is_vod = false;
    var start: i64 = 0;

    for i in 0..m3u8.len + 1 {
        if i == m3u8.len || m3u8[i] == 10 {
            var end = i;
            if end > start && m3u8[end - 1] == 13 { end -= 1; }
            let line = realtime_hls_core::_k_sub(m3u8[..], start, end);
            if realtime_hls_core::starts_with(line, "#EXT-X-TARGETDURATION:") {
                let td = realtime_hls_core::parse_int_prefix(realtime_hls_core::_k_sub(line, 22, line.len));
                if td <= 0 { return HlsPlaylist { ok: false, rc: 2, .. }; }
                target_dur = td;
            } else if realtime_hls_core::starts_with(line, "#EXTINF:") {
                if target_dur <= 0 { return HlsPlaylist { ok: false, rc: 2, .. }; }
                let seg_dur = realtime_hls_core::parse_int_prefix(realtime_hls_core::_k_sub(line, 8, line.len));
                if seg_dur <= 0 || seg_dur > target_dur {
                    return HlsPlaylist { ok: false, rc: 3, target_duration: target_dur, .. };
                }
                segs += 1;
                tot_dur += seg_dur;
            } else if line == "#EXT-X-ENDLIST" {
                is_vod = true;
            }
            start = i + 1;
        }
    }
    if target_dur <= 0 {
        return HlsPlaylist { ok: false, rc: 2, .. };
    }
    return HlsPlaylist {
        ok:              true,
        rc:              0,
        target_duration: target_dur,
        segments:        segs,
        total_duration:  tot_dur,
        is_vod:          is_vod,
    };
}
