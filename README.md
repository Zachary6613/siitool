# siitool

EtherCAT SII/EEPROM 和 ESI/XML 文件解析工具。

支持查看和打印 SII/EEPROM 二进制文件以及 ESI/XML 文件的内容，并可以从 ESI/XML 文件生成有效的 SII 二进制文件。

## 项目结构

```
siitool/
├── src/              # 源文件
├── include/
│   ├── *.h           # 项目头文件
│   └── libxml/       # 内置 libxml（头文件 + 静态库）
├── build/            # 构建输出目录
├── examples/         # 示例文件
└── Makefile
```

## 编译

### Linux

```bash
make
```

### Windows（交叉编译）

```bash
make CROSS_WIN=x86_64-w64-mingw32
```

> **无需安装任何依赖**，libxml2 已内置在 `include/libxml/` 中。

## 用法

```bash
./siitool [-h] [-v] [-p] [-D] [-o outfile] [filename]
```

| 选项 | 说明 |
|------|------|
| `-h` | 显示帮助信息 |
| `-v` | 显示版本号 |
| `-p` | 以人类可读格式打印内容 |
| `-D` | 打印 CoE 对象字典（仅 ESI/XML） |
| `-m` | 将 PDO 映射写入 SII 文件 |
| `-c` | 将 DC 配置写入 SII 文件 |
| `-o <name>` | 指定输出文件名 |
| `-d <num>` | 选择设备编号（默认 0） |

支持的文件格式：SII（二进制）和 ESI/XML。

### 示例

```bash
# 查看 ESI/XML 文件内容
./siitool -p examples/Somanet_CtrlProto.xml

# 查看 SII 二进制文件内容
./siitool -p examples/sii_example.bin

# 打印 ESI 中的 CoE 对象字典
./siitool -D examples/Somanet_CiA402-single.xml

# 打印多设备 ESI 中第 2 个设备的对象字典
./siitool -D -d 1 examples/Somanet_CiA402-multi.xml

# 从 ESI 生成 SII 二进制文件
./siitool -o output.bin examples/Somanet_CiA402-single.xml
```

## CoE 对象字典

`-D` 选项会解析 ESI 文件 `<Device><Profile><Dictionary>` 下的对象字典，
并把 RECORD / ARRAY 类型的复杂对象展开成每个子索引一行：

```
CoE object dictionary: 40 entries
Index  Sub  Name                     Type      Bits  Access  Default
0x1000 0    Device Type              UDINT     32    ro      92010270
0x1018 0    SubIndex 000             USINT     8     ro      04
0x1018 1    Vendor ID                UDINT     32    ro      d2220000
```

作为库使用时，对应的 C API 在 `include/esi.h` 中：

```c
EsiDict *esi_parse_dictionary(EsiData *esi, int device_number);
void     esi_dict_release(EsiDict *dict);
size_t   esi_dict_count(const EsiDict *dict);
const struct _esi_dict_entry *esi_dict_entry(const EsiDict *dict, size_t i);
```

`struct _esi_dict_entry` 字段：`index` / `subindex` / `name` / `type` /
`bit_size` / `access` / `default_data`（`default_data` 为 ESI 中的原始十六进制字节串）。

## 安装

```bash
sudo make install
```

默认安装到 `/usr/local/bin`，同时安装 man 手册页。

## 清理

```bash
make clean
```

## 许可证

参见项目中的 `LICENSE` 文件。