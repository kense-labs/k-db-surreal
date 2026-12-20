import std;
import db_surreal from "..";

fn main() {
    var s = db_surreal::SurrealSession { ns_id: 1, db_id: 2, .. };
    assert(db_surreal::add_record(s, 1, 2, 10, 5));
    assert(db_surreal::add_record(s, 1, 2, 10, 8));
    assert(db_surreal::add_record(s, 1, 3, 10, 99));

    let r = db_surreal::query_table(s, 1, 10, 5);
    assert(r.ok && r.rows == 2 && r.sum_vals == 13);

    var unset = db_surreal::SurrealSession { ns_id: 1, db_id: 0, .. };
    let bad = db_surreal::query_table(unset, 2, 10, 5);
    assert(!bad.ok && bad.rc == 1 && bad.req_id == 2);
    assert(db_surreal::surreal_diagnostic(bad.rc) == "namespace or database not selected");
    // diagnostic coverage
    assert(db_surreal::surreal_diagnostic(0) == "ok");
    assert(db_surreal::surreal_diagnostic(1) == "namespace or database not selected");
    assert(db_surreal::surreal_diagnostic(99) == "invalid table id or page limit");
    assert(db_surreal::surreal_diagnostic(-1) == "invalid table id or page limit");
    // edge coverage
    let inv = db_surreal::query_table(s, 0, 10, 5);
    assert(!inv.ok && inv.rc == 2 && inv.req_id == 0);
    print("E2E OK");
}
