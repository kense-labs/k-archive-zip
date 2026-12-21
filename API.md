# 压缩归档接口草案

建议导入名为 `archive_zip`。以下为讨论用伪签名，未承诺 K ABI。

```text
open_member(input, options) -> Result
zip_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 归档输入与资源预算，首个夹具使用「为压缩归档构造最小有效归档输入与资源预算，调用 open_member。对照组覆盖空文件、嵌套目录与大块数据」 |
| 成功 | 返回数据块与元信息，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。损坏数据或超过额度时停止 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

## 单文件 ZIP32

pack_single(name, data, budget, out) 用固定 Huffman 和 32 KiB LZ77 窗口生成 DEFLATE 数据与带签名的描述符、中央目录和结束记录。时间固定为 1980-01-01，Unix 模式 0600。budget 限制整个输出长度。单个文件名必须为 1–255 字节的 UTF-8 基名，不接受路径、冒号、控制字节和点目录。原文最多 67108896 字节，可容纳 64 MiB 的数据库与 32 字节快照摘要。

inspect_single(data, budget, info) 检查 ZIP32 结构及声明的原文额度，返回 Member 的文件名 name、压缩方式 method、正文起点 payload、压缩长度 packed、原始长度 size、校验值 crc 和描述符标记 descriptor。unpack_single(data, budget, out, info) 额外验证 DEFLATE、实际大小和 CRC-32。两者接受 STORE 和 DEFLATE、带或不带签名的数据描述符，归档最多 76000000 字节。检查本地记录、描述符、中央目录和结束记录的一致性。成功替换输出，失败保留原值。预算约束字节长度，内存还包括输入、暂存和复制开销。

open_member 保留原有本地 STORE 扫描和追加语义。若首条为 DEFLATE 或使用描述符，改走单成员完整校验。恢复快照时需使用 unpack_single，另行核对数据库尾部 SHA-256 和页结构。未支持 ZIP64、多卷、加密、归档注释、多文件 DEFLATE 或文件系统解包。

## 扩展接口

- `pack_stored(name, data, budget, out) -> bool`：以 STORE（无压缩，method 0）方式写出单文件 ZIP32 归档。
- `list_members(data, out) -> bool`：列出归档中的所有合法成员元数据（支持单文件 ZIP32 与多成员本地 STORE 归档）。
- `has_member(data, name) -> bool`：不解压载荷，快速检测归档中是否包含指定名称的成员。
