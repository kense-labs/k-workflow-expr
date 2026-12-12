import std;
import workflow_expr from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    let cases = ["success()", "failure()", "cancelled()", "always()", "env.enabled", "!env.enabled", "failure() && env.enabled", "success() || failure()"];
    for status in 1..4 { for enabled in [false, true] {
        let context = if enabled { "{\"env\":{\"enabled\":true}}" } else { "{\"env\":{\"enabled\":false}}" };
        let answer = [status == 1, status == 2, status == 3, true, status == 1 && enabled, status == 1 && !enabled, status == 2 && enabled, status != 3];
        for i in cases.len {
            var out = workflow_expr::Result { .. };
            let rc = workflow_expr::evaluate(cases[i], context, status, out);
            law(k, answer[i] && status != 3, out.dispatch, rc == 0 && out.truth == answer[i]); k += 1;
        }
    } }
}
