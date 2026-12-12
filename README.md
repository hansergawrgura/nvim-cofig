# Neovim 配置与使用指南

这套配置以 Neovim 0.12 为基线，面向 C、C++、Java 和 Python 的单文件练习与小程序。Leader 是空格。

## 结构

```text
nvim/
├── init.lua                 # 编辑器选项、按键与模块入口
├── lua/config/              # 补全、模板、Ctags、运行器、工具查找
├── lsp/                     # clangd、JDT LS、Pyright
├── after/ftplugin/          # C、C++、Java、Python 的缩进
├── templates/               # C++、Java、Python 新文件模板
├── nvim-pack-lock.json       # 插件版本
├── AGENTS.md                # 贡献规范
├── ARCHITECTURE.md          # 模块职责
├── CHANGELOG.md             # 变更记录
└── spec/nvim/               # 提案、设计与实施清单
```

## 安装

现有配置的入口是 `~/.config/nvim/init.lua`。在 Windows 和 Ubuntu 上按 [跨平台安装指南](docs/SETUP.md) 安装。新机器克隆前请确保配置目录尚不存在，并登录获授权的 GitHub 账号。

```sh
brew install neovim gcc jdtls pyright universal-ctags
xcrun --find clangd
nvim
```

macOS 使用 Xcode 工具链提供的 `clangd`。Java 需要可用的 JDK，JDT LS 需要 Java 21 或更新版本。运行器使用有效的 `JAVA_HOME` 或 PATH 中的 `java` 和 `javac`。第一次启动时，`vim.pack` 会下载锁文件中记录的 Blink 和括号插件。

## 日常编辑

普通模式下按下列快捷键。「Space」表示前导键，后续按键依次输入。

| 按键 | 功能 |
| --- | --- |
| `Space w` | 保存当前文件 |
| `Space wq` | 保存并退出 |
| `Space q` | 退出；当前文件有未保存修改时会提示 |
| `Space b` | 编译当前文件，或仅检查 Python 语法 |
| `Space r` | 编译并运行当前文件，或直接执行 Python |

启用了行号、相对行号、真彩色和持久撤销。C 缩进 2 空格，C++、Java、Python 缩进 4 空格，Tab 按对应宽度插入空格。输入括号或引号时，`nvim-autopairs` 会插入配对字符，也支持括号内换行。

## 补全

插入模式下直接输入代码。以 C++ 为例，声明 `std::vector<int> values;`，然后输入 `values.`，可以看到 `push_back` 和 `size` 等成员。

| 按键 | 功能 |
| --- | --- |
| `Tab` / `Shift-Tab` | 选择下一项 / 上一项 |
| `Enter` | 确认选中项；菜单关闭时换行 |
| `Ctrl-Space` | 手动打开菜单 |
| `Ctrl-e` | 关闭菜单 |
| `Ctrl-n` / `Ctrl-p` | 也可以选择下一项 / 上一项 |

Blink 默认高亮第一项，确认时才插入。候选菜单左边显示名称和参数，右边显示类型。选中后片刻会展示可用文档。无候选时，Tab 键继续处理代码片段跳转和原有按键行为。需要换行时，可以先按 `Ctrl-e` 关闭菜单。

C/C++ 语义候选来自 clangd，Java 来自 JDT LS，Python 来自 Pyright。另有路径和缓冲区候选。C/C++ 可运行 `:NvimTags` 建立额外的源码符号索引。补全排查用 `:checkhealth vim.lsp` 和 `:BlinkCmp status`。

## 模板

打开一个尚不存在的命名文件，模板会自动进入缓冲区，保存后才创建磁盘文件。可以一步撤销。已有文件（含空文件）和未命名缓冲区保留原样。

- `nvim main.cpp` 插入 `iostream`、`vector`、`algorithm`、`string`、`map` 等标准头文件和 `main()`。自动进入插入模式，从函数体的四个空格后开始。
- `nvim main.py` 插入 `main()`、`pass` 和入口判断。
- `nvim Hello.java` 插入 `public class Hello` 和 `main(String[] args)`。文件名需是配置支持的合法类名。
- C 文件支持补全、缩进和运行，模板适用于上述三种扩展名。

## 编译和运行

- **C / C++** 使用 GNU `gcc` / `g++`（macOS 用 Homebrew，Ubuntu 用系统 GCC，Windows 用 MSYS2 UCRT64），分别采用 C17 / C++17，开启 `-Wall -Wextra`。支持单源文件和它包含的头文件。
- **Java** 使用 `javac` 编译，用 `java` 运行。单文件运行支持无包声明且类名与文件名一致的程序。
- **Python** 优先使用活动虚拟环境，再找项目 `.venv`，最后使用系统 Python 3。`Space b` 仅检查语法，`Space r` 执行脚本。

运行前会保存修改，编译成功后才启动终端进程。程序可从终端输入数据，退出后仍可查看输出。构建产物放在 Neovim 缓存中，运行目录是源码所在目录。`:LocalBuild` 和 `:LocalRun` 是对应的命令入口。

## 当前决策

- 使用模块化 Lua 与内置 `vim.pack`，插件版本随仓库管理。Blink 用 Lua 模糊匹配。
- C/C++ 使用 clangd 做编辑器语义分析，由各平台的 GNU GCC 负责实际编译运行。clangd 可读取已有的项目编译数据库。
- 首版聚焦单文件练习。项目搜索、保存时格式化、多文件构建、Maven/Gradle 和调试器暂缓。
- 提案、技术设计和实施清单在 `spec/nvim/`。模块边界在 `ARCHITECTURE.md`，用户可见的变化记在 `CHANGELOG.md`。

跨平台范围与验证状态见 [支持规范](spec/cross-platform/PRD.md) 和 [验收清单](spec/cross-platform/TASKS.md)。
