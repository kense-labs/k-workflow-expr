namespace workflow_expr;
import std;
import .internal.val;
import .internal.expr;
struct Result { truth: bool = false, dispatch: bool = false }
inline fn expr_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid status or size"; } if rc == 2 { return "invalid context"; } return "invalid expression";
}
fn evaluate(condition: const u8[:], json_context: const u8[:], status: i64, out: Result&) -> i64 {
    if condition.len > 4096 || json_context.len > 65536 || status < 1 || status > 3 { return 1; }
    var p = val::Pool { .. };
    let root, err = val::parse_json(p, json_context);
    if err.len > 0 || root < 0 || p.vals[root].kind != val::KIND_OBJ { return 2; }
    var ctx = expr::EvalContext { root_obj: root, is_step: true, job_status: status as i32, .. };
    let matched, problem = expr::eval_bool(p, ctx, condition, expr::STATUS_SUCCESS);
    if problem.len > 0 { return 3; }
    out = Result { matched, matched && status != 3 }; return 0;
}
