# k-archive-zip

K0282 · 压缩归档 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

保留本地 STORE 扫描。单文件 ZIP32 支持 STORE 与 DEFLATE 读取、数据描述符、中央目录检查、CRC-32 和固定 Huffman 压缩写出。文件名限 UTF-8 基名。未支持 ZIP64、加密、多文件压缩和归档注释。

## 架构与安装

根门面 [`archive_zip.k`](archive_zip.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import archive_zip;`：

```sh
k add kense-labs/k-archive-zip --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](archive_zip.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：保留 6ee71d7 的 48 项。独立 Info-ZIP 样本的 149 个前缀、512 种故障组合，另测 3 种模式、41 个长度、3 个预算边界共 369 项写入与读回。未穷举所有编码或证明内存上界。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
