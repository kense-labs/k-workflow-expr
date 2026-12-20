import std;
import workflow_expr from "..";
import workflow_expr.internal.val;
import workflow_expr.internal.expr;
fn main() {
    let job = "{\"github\":{\"ref\":\"refs/heads/main\"},\"steps\":{\"build\":{\"outputs\":{\"tag\":\"v1\"}}}}";
    var out = workflow_expr::Result { .. };
    assert(workflow_expr::evaluate("github.ref == 'refs/heads/main' && startsWith(steps.build.outputs.tag, 'v')", job, 1, out) == 0 && out.dispatch);
    var independent = workflow_expr::Result { .. };
    assert(workflow_expr::evaluate("failure() || cancelled()", job, 2, independent) == 0 && independent.dispatch);
    assert(workflow_expr::evaluate("contains('ABC', 'b')", job, 2, out) == 0 && !out.dispatch);
    assert(workflow_expr::evaluate("always()", job, 3, out) == 0 && out.truth && !out.dispatch);
    assert(workflow_expr::evaluate("cancelled()", job, 3, out) == 0 && out.truth && !out.dispatch);
    let rc = workflow_expr::evaluate("failure() &&", job, 2, out);
    assert(workflow_expr::expr_diagnostic(rc) == "invalid expression" && out.truth && !out.dispatch);
    assert(workflow_expr::evaluate("hashFiles('**')", job, 1, out) != 0);
    assert(workflow_expr::evaluate("true", "[]", 1, out) != 0);
    assert(workflow_expr::evaluate("true", job, 4, out) != 0 && independent.dispatch);
    assert(workflow_expr::evaluate("failure() || cancelled()", job, 2, out) == 0 && out.dispatch);
    exercise_expr_branches();
    print("E2E OK");
}

fn ex_ok(e: const u8[:], ctx_json: const u8[:], expect_truth: bool) {
    var out = workflow_expr::Result { .. };
    assert(workflow_expr::evaluate(e, ctx_json, 1, out) == 0 && out.truth == expect_truth);
}

fn ex_err(e: const u8[:], ctx_json: const u8[:]) {
    var out = workflow_expr::Result { .. };
    assert(workflow_expr::evaluate(e, ctx_json, 1, out) != 0);
}

fn exercise_expr_branches() {
    // 1. val.k branches
    var vp = val::Pool { .. };
    let rich = "{\"z\":null,\"b\":true,\"c\":false,\"d\":-7,\"e\":1.5,\"f\":1.0,\"g\":[],\"h\":[1,2],\"i\":{},\"s\":\"\\\"\\\\\\/\\b\\f\\n\\r\\t\\u0041\\u00e9\\u4e2d\\uD83D\\uDE00\"}";
    let rid, rerr = val::parse_json(vp, rich);
    assert(rid >= 0 && rerr.len == 0);
    let jbads = ["", "\"", "\"\\", "\"\\x\"", "\"\\u12\"", "\"\\uGGGG\"", "\"\x01\"", "{1}", "{\"a\"1}", "{\"a\":1", "{\"a\":1 2}", "{\"a\":@}", "[1", "[1 2]", "[@]", "-", "@", "1 2"];
    for jb in jbads { let bid, berr = val::parse_json(vp, jb); assert(bid < 0 && berr.len > 0); }
    let did, derr = val::parse_json(vp, "{\"a\":1,\"a\":2}"); assert(did >= 0 && derr.len == 0);
    let harr = val::obj_get(vp, rid, "h");
    assert(val::arr_get(vp, harr, 99) == -1 && val::arr_get(vp, -1, 0) == -1);
    assert(val::obj_get_ci(vp, rid, "MISSING") == -1 && val::obj_get_ci(vp, -1, "a") == -1);
    assert(val::obj_get(vp, rid, "missing") == -1);
    assert(val::ends_with_fold("AbC", "bc") && !val::ends_with_fold("a", "ab"));
    assert(val::find_fold("aBc", "") == 0 && val::find_fold("a", "ab") == -1 && val::find_fold("abx", "abc") == -1 && val::find_fold("xxAbCy", "abc") == 2);
    var jo1 = str(""); val::to_json(vp, rid, jo1, 0, false); assert(jo1.len > 0);
    var jo2 = str(""); val::to_json(vp, rid, jo2, 2, true); assert(jo2.len > 0);
    var jo3 = str(""); val::to_json(vp, rid, jo3, 2, false); assert(jo3.len > 0);
    var jo4 = str(""); val::to_json(vp, -1, jo4, 0, true); assert(jo4[..] == "null");

    // 2. expr.k operators, literals, coercions, comparisons, indexing, deref, builtins, errors
    let ctx = "{\"github\":{\"ref\":\"main\",\"arr\":[{\"k\":\"v1\"},{\"k\":\"v2\"}],\"nums\":[1,2],\"obj\":{\"a\":1,\"b\":2},\"n\":null,\"f\":1.5,\"i\":1.0,\"neg\":-1,\"s\":\"0x10\"}}";
    ex_ok("(true)", ctx, true);
    ex_ok("!false && !0 && !0.0 && !'' && !null && !NaN", ctx, true);
    ex_ok("1 && 1.5 && 'x' && github.nums && github.obj", ctx, true);
    ex_ok("'it''s' == 'it''s' && 'a' != 'b' && 'a' < 'b' && 'a' <= 'a' && 'b' > 'a' && 'b' >= 'b'", ctx, true);
    ex_ok("null == null && null <= null && null >= null && !(null < null)", ctx, true);
    ex_ok("github.nums == github.nums && !(github.nums != github.nums) && !(github.nums < github.nums)", ctx, true);
    ex_ok("github.nums != github.obj", ctx, true);
    ex_ok("0x10 == 16 && -0x10 == -16 && +1.5 == 1.5 && .5 == 0.5 && 1e2 == 100 && 1E+2 == 100 && 1e-1 < 1", ctx, true);
    ex_ok("999999999999999999999999999999 > 0 && Infinity == Infinity", ctx, true);
    ex_ok("'' == 0 && 'Infinity' == Infinity && '+Infinity' == Infinity && '-Infinity' < Infinity && 'NaN' != 0", ctx, true);
    ex_ok("'0x10' == 16 && '0xZZ' != 0 && '1.5' == 1.5 && 'bad' != 0 && true == 1 && false == 0 && null == 0 && github.obj != 0", ctx, true);
    ex_ok("1 < 2 && 1 <= 1 && 2 > 1 && 2 >= 2 && 1 != 2", ctx, true);
    ex_ok("github.arr.*.k[0] == 'v1' && github.arr.k[1] == 'v2' && github.arr.k[99] == null", ctx, true);
    ex_ok("github['ref'] == 'main' && github.obj.* != null && github.n.* != null && github.n.x == null && github.missing == null", ctx, true);
    ex_ok("github.nums[true] == null && env != null && success()", ctx, true);
    ex_ok("contains(github.nums, 2) && !contains(github.nums, 9) && endsWith('Hello', 'LO')", ctx, true);
    ex_ok("join(github.nums, '-') == '1-2' && join(github.nums) == '1,2' && join('solo', '-') == 'solo'", ctx, true);
    ex_ok("format('{{a}}={0},{1},{2},{3},{4},{5},{6},{7},{8},}}', null, true, false, 7, 1.5, 1.0, NaN, Infinity, github.nums) != ''", ctx, true);
    ex_ok("format('{0}', github.obj) == 'Object'", ctx, true);
    ex_ok("toJSON(github.obj) != '' && fromJSON('{\"x\":1}').x == 1", ctx, true);
    // rewrite_sub_expr (${{ ... }} templates)
    ex_ok("${{ github.ref }}", ctx, true);
    ex_ok("hi {0} 'a' ${{ github.ref }} ${{ 'it''s }}' }} end", ctx, true);
    ex_ok("false && true", ctx, false);
    ex_ok("true || false", ctx, true);
    ex_ok("false || true", ctx, true);
    ex_ok("contains('ABC', 'b')", ctx, true);

    // Direct expr::eval_expr / rewrite_sub_expr edge cases (non-step job status, unclosed ${{, -Infinity)
    let rw1, had1, re1 = expr::rewrite_sub_expr("plain", false); assert(!had1 && re1.len == 0 && rw1[..] == "plain");
    let rw2, had2, re2 = expr::rewrite_sub_expr("${{ 'unclosed }}", false); assert(had2 && re2.len > 0 && rw2.len == 0);
    let rw3, had3, re3 = expr::rewrite_sub_expr("x ${{ 'a''b' }} y", true); assert(had3 && re3.len == 0 && rw3.len > 0);
    var ep = val::Pool { .. };
    var ninf_s = str("");
    expr::coerce_to_string_into(ep, val::new_float(ep, -1.0 / 0.0), ninf_s);
    assert(ninf_s[..] == "-Infinity");
    var ectx = expr::EvalContext { root_obj: val::new_obj(ep), is_step: false, needs_all_success: true, needs_any_failure: true, .. };
    let v_s, e_s = expr::evaluate_direct(ep, ectx, "success() && failure()", expr::STATUS_NONE);
    assert(v_s >= 0 && e_s.len == 0);
    let v_d, e_d = expr::evaluate_direct(ep, ectx, "", expr::STATUS_ALWAYS);
    assert(v_d >= 0 && e_d.len == 0);
    let _ = expr::evaluate_direct(ep, ectx, "1", expr::STATUS_FAILURE);
    let _ = expr::evaluate_direct(ep, ectx, "1", expr::STATUS_CANCELLED);
    let _ = expr::evaluate_direct(ep, ectx, "1", expr::STATUS_SUCCESS);

    // Error paths in parser & evaluator
    let ebads = [
        "(true", "'unterm", "0x", "1e+", "contains(1", "contains(1 2)", "contains(1)",
        "startsWith(1)", "endsWith(1)", "format()", "format('{a}', 1)", "format('{5}', 1)",
        "format('}x')", "format('{0')", "join()", "toJSON()", "fromJSON()", "fromJSON(1)", "fromJSON('{bad')",
        "unknownFn()", "jobs.a", "nope.a", "1 2", "@", "github.", "github[", "github[0",
        "!nope", "nope && true", "nope || true", "nope == 1", "1 == nope", "nope.x", "nope.*", "nope[0]", "github[nope]", "contains(nope, 1)",
        "${{ unclosed",
    ];
    for eb in ebads { ex_err(eb, ctx); }
    assert(workflow_expr::expr_diagnostic(0) == "ok");
    assert(workflow_expr::expr_diagnostic(1) == "invalid status or size");
    assert(workflow_expr::expr_diagnostic(2) == "invalid context");
    assert(workflow_expr::expr_diagnostic(3) == "invalid expression");
}
