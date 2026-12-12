# k-rpc-deadline

K0469 · 截止时间传播 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

解析 gRPC 超时值并按本地单调纳秒时钟、保留时间与下游上限生成不超过预算的超时字段，必要时向下取整。单次调用只交付一次，显式取消或到期后拒绝响应。调用者提供时钟及传输耗时预留，不调度系统定时器或自动写入 HTTP/2 头。

## 使用与验证

在消费项目运行 `k add kense-labs/k-rpc-deadline` 和 `k lock`，然后在源码中使用 `import rpc_deadline;`。

[实现](rpc_deadline.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

九个时刻、五档下游上限、四档保留时间以及活动、取消、已交付状态，另核对六种单位的十个进位边界。TCP 回环交换超时字段并检查迟到、重复和取消，未测试跨语言 RPC 运行时。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
