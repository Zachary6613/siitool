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
./siitool [-h] [-v] [-p] [-o outfile] [filename]
```

| 选项 | 说明 |
|------|------|
| `-h` | 显示帮助信息 |
| `-v` | 显示版本号 |
| `-p` | 以人类可读格式打印内容 |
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

# 从 ESI 生成 SII 二进制文件
./siitool -o output.bin examples/Somanet_CiA402-single.xml
```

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