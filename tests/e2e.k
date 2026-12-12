import std;
import workflow_expr from "..";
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
    print("E2E OK");
}
