# k-num-fixed

K0167 · 二进制定点 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

两个同尺度 i64 二进制定点数相乘，0–63 个小数位。保留完整 128 位乘积，再按中点取偶或精确模式转换。越界与精度损失分别报告，不改变旧输出。不含不同尺度混算。

## 使用与验证

在消费项目运行 `k add kense-labs/k-num-fixed` 和 `k lock`，然后在源码中使用 `import num_fixed;`。

[实现](num_fixed.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

十个含最小负数与大乘积的原始值两两组合、七种尺度和两种策略，用 Python Fraction 离线精确舍入判定 1400 项。端到端另测尺度越界、负中点、最大正值和独立重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
