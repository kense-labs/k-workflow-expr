# k-workflow-expr

K0942 · 条件表达式求值 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

从 kact 提取表达式和 JSON 上下文求值。输入 1 成功、2 失败、3 已取消，分别输出条件真值及是否允许派发。支持步骤输出、比较、布尔组合和状态函数。取消后不派发，错误保留旧输出。禁止 hashFiles 和容器调用，不执行任务。

## 使用与验证

在消费项目运行 `k add kense-labs/k-workflow-expr` 和 `k lock`，然后在源码中使用 `import workflow_expr;`。

[实现](workflow_expr.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

八种表达式、三种状态及两个环境开关，共 48 个组合。独立真值表核对默认成功条件、显式状态和取消优先级。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
