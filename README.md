# k-rpc-deadline

K0469 · 截止时间传播 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

解析 gRPC 超时值并按本地单调纳秒时钟、保留时间与下游上限生成不超过预算的超时字段，必要时向下取整。单次调用只交付一次，显式取消或到期后拒绝响应。调用者提供时钟及传输耗时预留，不调度系统定时器或自动写入 HTTP/2 头。

## 架构与安装

公开接口与实现位于 [`rpc_deadline.k`](rpc_deadline.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import rpc_deadline;`：

```sh
k add kense-labs/k-rpc-deadline --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](rpc_deadline.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：九个时刻、五档下游上限、四档保留时间以及活动、取消、已交付状态，另核对六种单位的十个进位边界。TCP 回环交换超时字段并检查迟到、重复和取消，未测试跨语言 RPC 运行时。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
