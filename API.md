# 二进制定点接口草案

建议导入名为 `num_fixed`。以下为讨论用伪签名，未承诺 K ABI。

```text
fixed_mul(a, b, bits, exact, out) -> i64
fixed_add(a, b, bits, out) -> i64
fixed_sub(a, b, bits, out) -> i64
fixed_rescale(a, from_bits, to_bits, exact, out) -> i64
fixed_from_int(v, bits, out) -> i64
fixed_to_int(a, bits, exact, out) -> i64
fixed_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 带精度的数值，首个夹具使用「为二进制定点构造最小有效带精度的数值，调用 fixed_mul。对照组覆盖零、最小正数和边界值」 |
| 成功 | 返回数值与精度信息，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。溢出或精度不足时显式报告 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
