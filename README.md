# k-workflow-expr

K0942 · 条件表达式求值 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

从 kact 提取表达式和 JSON 上下文求值。输入 1 成功、2 失败、3 已取消，分别输出条件真值及是否允许派发。支持步骤输出、比较、布尔组合和状态函数。取消后不派发，错误保留旧输出。禁止 hashFiles 和容器调用，不执行任务。

## 架构与安装

根门面 [`workflow_expr.k`](workflow_expr.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import workflow_expr;`：

```sh
k add kense-labs/k-workflow-expr --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](workflow_expr.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：八种表达式、三种状态及两个环境开关，共 48 个组合。独立真值表核对默认成功条件、显式状态和取消优先级。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
