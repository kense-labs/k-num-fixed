# 有限域契约验证

- 实现提交 `39ac09d35c55d6fd63c0119cb1183ecb11e080e6`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为两个同尺度 i64 二进制定点数相乘，0–63 个小数位。保留完整 128 位乘积，再按中点取偶或精确模式转换。越界与精度损失分别报告，不改变旧输出。不含不同尺度混算。
- [独立判据及枚举](model.k) 生成 1432 个观察值，期望为真的有 922 个，为假的有 510 个。
- 输入边界为十个含最小负数与大乘积的原始值两两组合、七种尺度和两种策略，用 Python Fraction 离线精确舍入判定 1400 项。端到端另测尺度越界、负中点、最大正值和独立重放。
- 契约文件 SHA-256 为 `032bf281720a0cb34e8cc98c6912f0325b47b4a49d82309aa285b98e4f9814c8`。

## 结果

```text
states: 2863 generated, 1432 distinct, 0 left on queue, depth 2
actions (times enabled): Done=1431 Evaluate=1431
VERDICT: PASS
states: 2865 generated, 1433 distinct, 0 left on queue, depth 2
actions (times enabled): Done=1432 Evaluate=1432
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `sticky || (low & 1) != 0` 改为 `sticky || (low & 1) == 0` 后，第 198 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
