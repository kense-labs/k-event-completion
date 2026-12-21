# 有限域契约验证

- 实现提交 `c80fceea6e31ac82f9437854ba2512ff0209e7ef`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为异步完成队列，按 FIFO 弹出完成事件并校验任务令牌代次，自动丢弃已撤销任务的过期完成项。
- [独立判据及枚举](model.k) 生成 12 个观察值，期望为真的有 5 个，为假的有 7 个。
- 输入边界为队列项状态（有效/已撤销）与队空边界共 32 组出队校验。
- 契约文件 SHA-256 为 `67b827bf40919cea6cbb00b9f0a8d7519093547fde23589c86359378796668fc`。

## 结果

```text
states: 23 generated, 12 distinct, 0 left on queue, depth 2
actions (times enabled): Done=11 Evaluate=11
VERDICT: PASS
states: 25 generated, 13 distinct, 0 left on queue, depth 2
actions (times enabled): Done=12 Evaluate=12
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `        if q.revoked[idx] == 0 {` 改为 `        if true {` 后，第 7 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
