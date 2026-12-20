# k-num-fixed

K0167 · 二进制定点 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

两个同尺度 i64 二进制定点数相乘，0–63 个小数位。保留完整 128 位乘积，再按中点取偶或精确模式转换。越界与精度损失分别报告，不改变旧输出。不含不同尺度混算。

## 架构与安装

公开接口与实现位于 [`num_fixed.k`](num_fixed.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import num_fixed;`：

```sh
k add kense-labs/k-num-fixed --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](num_fixed.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：十个含最小负数与大乘积的原始值两两组合、七种尺度和两种策略，用 Python Fraction 离线精确舍入判定 1400 项。端到端另测尺度越界、负中点、最大正值和独立重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
