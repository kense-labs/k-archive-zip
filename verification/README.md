# 有限域契约验证

- 实现提交 `7764d25d362780a0ed6dfa348e9d87b46c7d3d2b`，工具 `k v0.2.2-1-gad64ed9-dirty (runtime 2f7840622c2e)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为ZIP 本地记录扫描，支持 STORE 和 CRC-32，拒绝路径穿越。不支持 Deflate、数据描述符或中央目录完整性判定。
- [独立判据及枚举](model.k) 生成 48 个观察值，期望为真的有 13 个，为假的有 35 个。
- 输入边界为Python 标准库生成的固定归档样本，0 至 23 字节预算和末字节截断。未验证写出。
- 契约文件 SHA-256 为 `c8835fe4a82bc8716c58236b9dc035f34c4039dccfd67cd0f58719543056bec8`。

## 结果

```text
states: 95 generated, 48 distinct, 0 left on queue, depth 2
actions (times enabled): Done=47 Evaluate=47
VERDICT: PASS
states: 97 generated, 49 distinct, 0 left on queue, depth 2
actions (times enabled): Done=48 Evaluate=48
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `            if length > budget || little(data, p + 8, 2) != 0 || little(data, p + 22, 4) != length { return false; }` 改为 `            if length >= budget || little(data, p + 8, 2) != 0 || little(data, p + 22, 4) != length { return false; }` 后，第 11 号观察值出现反例。预期 1，实际 0，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
