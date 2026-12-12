# 有限域契约验证

- 实现提交 `ad1ddd8fd5bd65a91ee65ae13dbd72a098c1dec4`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为解析 gRPC 超时值并按本地单调纳秒时钟、保留时间与下游上限生成不超过预算的超时字段，必要时向下取整。单次调用只交付一次，显式取消或到期后拒绝响应。调用者提供时钟及传输耗时预留，不调度系统定时器或自动写入 HTTP/2 头。
- [独立判据及枚举](model.k) 生成 550 个观察值，期望为真的有 82 个，为假的有 468 个。
- 输入边界为九个时刻、五档下游上限、四档保留时间以及活动、取消、已交付状态，另核对六种单位的十个进位边界。TCP 回环交换超时字段并检查迟到、重复和取消，未测试跨语言 RPC 运行时。
- 契约文件 SHA-256 为 `d37f6d25e8151256fb1571757931723af770387c8baf615f262050c03563984a`。

## 结果

```text
states: 1099 generated, 550 distinct, 0 left on queue, depth 2
actions (times enabled): Done=549 Evaluate=549
VERDICT: PASS
states: 1101 generated, 551 distinct, 0 left on queue, depth 2
actions (times enabled): Done=550 Evaluate=550
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `now >= d.until` 改为 `now > d.until` 后，第 480 号观察值出现反例。预期 0，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
