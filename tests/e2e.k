import std;
import event_completion from "..";

fn main() {
    var q = event_completion::CompletionQueue { .. };
    assert(event_completion::push_completion(q, 10, true));
    assert(event_completion::push_completion(q, 20, false));
    let r = event_completion::pop_completion(q);
    assert(r.ok && r.token == 20 && r.skipped_stale == 1 && q.len == 0);

    let empty = event_completion::pop_completion(q);
    assert(!empty.ok && empty.rc == 1);
    assert(event_completion::completion_diagnostic(empty.rc) == "no live completion available");
    print("E2E OK");
}
