namespace event_completion;

import std;
import .internal.event_completion_core;

struct CompletionQueue {
    cap:     i64    = 4,
    head:    i64    = 0,
    tail:    i64    = 0,
    len:     i64    = 0,
    tokens:  i64[8] = [0; 8],
    revoked: i64[8] = [0; 8],
}

struct CompletionItem {
    ok:            bool = false,
    rc:            i64  = 0,
    token:         i64  = 0,
    skipped_stale: i64  = 0,
}

inline fn completion_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "no live completion available";
}

inline fn push_completion(q: CompletionQueue&, tok: i64, is_revoked: bool) -> bool {
    if tok <= 0 || q.len >= q.cap { return false; }
    q.tokens[(q.tail) & 7] = tok;
    q.revoked[(q.tail) & 7] = if is_revoked { 1 } else { 0 };
    q.tail = event_completion_core::wrap_next(q.tail, q.cap);
    q.len += 1;
    return true;
}

inline fn pop_completion(q: CompletionQueue&) -> CompletionItem {
    var skipped: i64 = 0;
    while q.len > 0 {
        let idx = q.head;
        q.head = event_completion_core::wrap_next(q.head, q.cap);
        q.len -= 1;
        if q.revoked[idx] == 0 {
            return CompletionItem { ok: true, rc: 0, token: q.tokens[(idx) & 7], skipped_stale: skipped };
        }
        skipped += 1;
    }
    return CompletionItem { ok: false, rc: 1, token: 0, skipped_stale: skipped };
}
