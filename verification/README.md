# 有限域契约验证

- 实现提交 `d30f9787240c3cb140a3f2bb6f2a9d71efe6b296`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为从 kact 提取表达式和 JSON 上下文求值。输入 1 成功、2 失败、3 已取消，分别输出条件真值及是否允许派发。支持步骤输出、比较、布尔组合和状态函数。取消后不派发，错误保留旧输出。禁止 hashFiles 和容器调用，不执行任务。
- [独立判据及枚举](model.k) 生成 48 个观察值，期望为真的有 15 个，为假的有 33 个。
- 输入边界为八种表达式、三种状态及两个环境开关，共 48 个组合。独立真值表核对默认成功条件、显式状态和取消优先级。
- 契约文件 SHA-256 为 `6289856aa95523bd5931e90ee91ac110248bdbbf3f657950a25f29e021a34a97`。

## 结果

```text
states: 95 generated, 48 distinct, 0 left on queue, depth 2
actions (times enabled): Done=47 Evaluate=47
VERDICT: PASS
states: 97 generated, 49 distinct, 0 left on queue, depth 2
actions (times enabled): Done=48 Evaluate=48
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `matched && status != 3` 改为 `matched && status == 3` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
