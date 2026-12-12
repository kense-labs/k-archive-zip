# k-archive-zip

K 语言的压缩归档库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

ZIP 本地记录扫描，支持 STORE 和 CRC-32，拒绝路径穿越。不支持 Deflate、数据描述符或中央目录完整性判定。

## 使用

```k
import archive_zip from "kense-labs/k-archive-zip@main";
```

[实际接口](archive_zip.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为Python 标准库生成的固定归档样本，0 至 23 字节预算和末字节截断。未验证写出。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
