import std;
import db_surreal from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for ns in 0..2 {
        for db in 0..2 {
            for tbl in 0..3 {
                for lim in 0..3 {
                    var s = db_surreal::SurrealSession { ns_id: ns, db_id: db, .. };
                    db_surreal::add_record(s, 1, 1, 1, 3);
                    db_surreal::add_record(s, 1, 1, 1, 4);
                    db_surreal::add_record(s, 1, 1, 2, 9);
                    let exp = ns > 0 && db > 0 && tbl > 0 && lim > 0;
                    var wr: i64 = 0;
                    var ws: i64 = 0;
                    if exp && tbl == 1 {
                        if lim == 1 { wr = 1; ws = 3; } else { wr = 2; ws = 7; }
                    } else if exp && tbl == 2 {
                        wr = 1; ws = 9;
                    }
                    let r = db_surreal::query_table(s, 5, tbl, lim);
                    let post = if exp { r.rc == 0 && r.rows == wr && r.sum_vals == ws } else { r.rc > 0 && r.rows == 0 && r.req_id == 5 };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
