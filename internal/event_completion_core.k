namespace event_completion_core;

import std;

inline fn wrap_next(i: i64, cap: i64) -> i64 {
    return (i + 1) % cap;
}
