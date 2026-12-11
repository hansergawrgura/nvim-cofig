# Neovim 首版提案

把 Neovim 配置成适合写单文件练习和小程序的终端编辑器。首版使用 blink.cmp，覆盖 C、C++、Java 和 Python 的补全、括号配对、自动缩进，以及当前文件的编译和运行。通过 Neovim 打开尚不存在的 C++、Python、Java 文件时，自动插入入口模板。

此前构想中的项目搜索、Lua LSP 和插件环境复现暂缓。本次交付为规范，后续以本目录为首版实现依据。

## 快捷键

Leader 为 `Space`。以下映射在普通模式生效。

| 按键 | 行为 |
| --- | --- |
| `<leader>q` | 执行 `:quit`，有未保存修改时由 Neovim 提示 |
| `<leader>w` | 保存当前文件 |
| `<leader>wq` | 保存并退出当前窗口 |
| `<leader>r` | C、C++、Java 保存后编译并运行；Python 保存后直接运行 |
| `<leader>b` | C、C++、Java 仅编译；Python 仅检查语法 |

## 首版边界

- C 和 C++ 使用 Homebrew GCC 编译，使用 clangd 提供语义补全，保留缓冲区单词和 Ctags 源码符号候选。Java 和 Python 也使用各自的语言服务器。
- 运行入口是当前文件。C、C++ 支持单源文件及其头文件；Java 支持无包声明、类名与文件名一致的单文件程序；Python 支持直接执行脚本。
- 暂缓 Make、CMake、Maven、Gradle、调试器和保存时格式化。Java 包项目的构建留待单独评估。
