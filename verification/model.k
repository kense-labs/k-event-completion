import std;
import event_completion from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for r0 in 0..2 {
        for r1 in 0..2 {
            for count in 0..3 {
                var q = event_completion::CompletionQueue { .. };
                if count >= 1 { let _ = event_completion::push_completion(q, 100, r0 == 1); }
                if count >= 2 { let _ = event_completion::push_completion(q, 200, r1 == 1); }
                var exp = false;
                var want_tok: i64 = 0;
                if count >= 1 && r0 == 0 { exp = true; want_tok = 100; }
                else if count >= 2 && r1 == 0 { exp = true; want_tok = 200; }
                let res = event_completion::pop_completion(q);
                let post = if exp { res.rc == 0 && res.token == want_tok } else { res.rc == 1 && q.len == 0 };
                law(idx, exp, res.ok, post);
                idx += 1;
            }
        }
    }
}
