# 条件表达式求值设计

## 责任范围

在持续集成场景中处理工作流与事件样本，仅负责条件表达式求值，向调用方交付执行计划或步骤事件。同领域的其他功能保持独立，见[职责分工](https://github.com/kense-labs/kense/tree/main/ecosystem/tracks/workflow.md)。

## 技术路径

- 建议采用提取评估。先核对 [kact/src/expr.k](https://github.com/kense-labs/kact/blob/main/src/expr.k) 已提供的能力，记录可以直接复用的接口和缺口。
- 依赖评审建议为「[k-doc-yaml](https://github.com/kense-labs/k-doc-yaml)」。这些引用只用于设计评审，不代表运行时依赖。
- 调用 `evaluate` 时的约束为「取消后不启动未派发的工作」。资源的归属、失败后的状态和释放时机须写入实现说明。

## 首版完成条件

提交最小调用示例，独立运行[验收用例](ACCEPTANCE.md)，记录 K 编译器版本、平台和失败输出。完成后在主仓库更新成熟度。
