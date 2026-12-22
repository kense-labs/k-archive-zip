# 有限域契约验证

- 实现提交 `c97aab92c5748d697757f2c6d345df4bde68ac4b`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为保留本地 STORE 扫描。单文件 ZIP32 支持 STORE 与 DEFLATE 读取、数据描述符、中央目录检查、CRC-32 和固定 Huffman 压缩写出。文件名限 UTF-8 基名。未支持 ZIP64、加密、多文件压缩和归档注释。
- [独立判据及枚举](model.k) 生成 1079 个观察值，期望为真的有 262 个，为假的有 817 个。
- 输入边界为保留 6ee71d7 的 48 项。独立 Info-ZIP 样本的 149 个前缀、512 种故障组合，另测 3 种模式、41 个长度、3 个预算边界共 369 项写入与读回。未穷举所有编码或证明内存上界。
- 契约文件 SHA-256 为 `2205ef6e40a6ece8d2b05c51feddbbfd18ab98d8c7eb09c0585bfb2a278435ed`。

## 结果

```text
states: 2157 generated, 1079 distinct, 0 left on queue, depth 2
actions (times enabled): Done=1078 Evaluate=1078
VERDICT: PASS
states: 2159 generated, 1080 distinct, 0 left on queue, depth 2
actions (times enabled): Done=1079 Evaluate=1079
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `bytes.len != m.size || checksum(bytes) != m.crc` 改为 `bytes.len != m.size` 后，第 213 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
