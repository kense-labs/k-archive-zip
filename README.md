# k-archive-zip

K0282 · 压缩归档 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

保留本地 STORE 扫描。单文件 ZIP32 支持 STORE 与 DEFLATE 读取、数据描述符、中央目录检查、CRC-32 和固定 Huffman 压缩写出。文件名限 UTF-8 基名。未支持 ZIP64、加密、多文件压缩和归档注释。

## 使用与验证

在消费项目运行 `k add kense-labs/k-archive-zip` 和 `k lock`，然后在源码中使用 `import archive_zip;`。

[实现](archive_zip.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

保留 6ee71d7 的 48 项。独立 Info-ZIP 样本的 149 个前缀、512 种故障组合，另测 3 种模式、41 个长度、3 个预算边界共 369 项写入与读回。未穷举所有编码或证明内存上界。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
