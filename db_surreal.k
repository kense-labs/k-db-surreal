namespace db_surreal;

import std;
import .internal.db_surreal_core;

struct SurrealSession {
    ns_id:   i64     = 0,
    db_id:   i64     = 0,
    count:   i64     = 0,
    rec_ns:  i64[16] = [0; 16],
    rec_db:  i64[16] = [0; 16],
    rec_tbl: i64[16] = [0; 16],
    rec_val: i64[16] = [0; 16],
}

struct TablePage {
    ok:       bool = false,
    rc:       i64  = 0,
    req_id:   i64  = 0,
    rows:     i64  = 0,
    sum_vals: i64  = 0,
}

inline fn surreal_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "namespace or database not selected"; }
    return "invalid table id or page limit";
}

inline fn add_record(s: SurrealSession&, ns: i64, db: i64, tbl: i64, val: i64) -> bool {
    if s.count >= 16 || ns <= 0 || db <= 0 || tbl <= 0 { return false; }
    let i = s.count;
    s.rec_ns[(i) & 15] = ns;
    s.rec_db[(i) & 15] = db;
    s.rec_tbl[(i) & 15] = tbl;
    s.rec_val[(i) & 15] = val;
    s.count = i + 1;
    return true;
}

inline fn query_table(sess: SurrealSession&, req_id: i64, tbl_id: i64, limit: i64) -> TablePage {
    if sess.ns_id <= 0 || sess.db_id <= 0 {
        return TablePage { ok: false, rc: 1, req_id: req_id, rows: 0, sum_vals: 0 };
    }
    if req_id <= 0 || tbl_id <= 0 || limit <= 0 {
        return TablePage { ok: false, rc: 2, req_id: req_id, rows: 0, sum_vals: 0 };
    }
    var rows:  i64 = 0;
    var total: i64 = 0;
    for i in 0..sess.count {
        if rows >= limit { break; }
        if sess.rec_ns[(i) & 15] == sess.ns_id && sess.rec_db[(i) & 15] == sess.db_id && sess.rec_tbl[(i) & 15] == tbl_id {
            rows += 1;
            total += sess.rec_val[(i) & 15];
        }
    }
    return TablePage { ok: true, rc: 0, req_id: req_id, rows: db_surreal_core::min_i64(rows, limit), sum_vals: total };
}
