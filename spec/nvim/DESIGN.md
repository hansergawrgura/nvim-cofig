# Neovim 技术设计

## 运行环境与模块

以本机 Neovim 0.12.6 和 macOS Homebrew 为基线。配置位于 `nvim/`。入口 `init.lua` 设置 Leader 后加载 `lua/config/` 中的编辑选项、映射、补全、模板和运行器。文件类型缩进放在 `after/ftplugin/`，语言服务器配置放在 `lsp/`。用内置 `vim.pack` 加载 `blink.cmp` 1.10.2 和 `windwp/nvim-autopairs`。Blink 使用 Lua 模糊匹配。 [Neovim 包管理](https://neovim.io/doc/user/pack/)

## 补全与缩进

| 补全前端 | 特点 |
| --- | --- |
| Neovim 原生补全（降级） | 内置缓冲区、tags 和 LSP 补全，依赖少。 [Neovim 插入补全](https://neovim.io/doc/user/insert.html) |
| blink.cmp（首版） | 自带 LSP、缓冲区、路径和代码片段来源，统一候选菜单。 [blink.cmp](https://github.com/Saghen/blink.cmp) |
| nvim-cmp | 通过独立来源插件接入 LSP、缓冲区和其他候选，便于自定义排序和映射。 [nvim-cmp](https://github.com/hrsh7th/nvim-cmp) |

补全前端负责触发、展示和确认候选。类型和成员等语义候选由语言服务器提供。C/C++ 使用 clangd，Java 使用 JDT LS，Python 使用 Pyright。

- **C / C++**：Blink 优先提供 clangd 的语义候选，同时支持缓冲区、路径和本地 tags 候选。clangd 优先使用项目的编译数据库，独立文件使用默认编译参数和标准库头文件。Homebrew GCC 仍负责实际构建和运行。Universal Ctags 为源码生成符号索引。提供 `:NvimTags` 手动刷新，扫描当前 Git 工作树根目录或独立文件所在目录，并写入 Neovim 缓存；为对应缓冲区设置本地 `tags`。用 `ctags --version` 确认安装的是 Universal Ctags。缺少工具或索引时继续提供缓冲区单词候选。 [clangd 编译参数](https://clangd.llvm.org/design/compile-commands) · [Universal Ctags](https://docs.ctags.io/en/latest/man/ctags.1.html)
- **Java / Python**：使用内置 LSP，Java 接 Eclipse JDT LS（服务端运行需要 JDK 21 或更新版本），Python 接 Pyright（`pyright-langserver --stdio`）。通过内置 LSP 配置注册 Blink 的客户端能力，由 Blink 提供语义候选。JDT LS 的 `-data` 目录按项目根区分并放在 Neovim 缓存；独立文件以文件目录为根。Python 优先使用活动虚拟环境，其次用项目 `.venv`，再回退到 `python3`，运行器与 Pyright 使用同一个解释器选择。服务未就绪时使用 Blink 的缓冲区候选。Blink 安装失败时启用原生缓冲区补全。 [Neovim LSP](https://neovim.io/doc/user/lsp/) · [Eclipse JDT LS](https://github.com/eclipse-jdtls/eclipse.jdt.ls) · [Pyright](https://github.com/microsoft/pyright)
- **补全外观**：菜单采用圆角边框，左侧显示候选，右侧显示类型文字。默认高亮第一项，确认时才插入。文档在选中候选后短暂延迟显示。
- **插入交互**：`Tab` / `Shift-Tab` 向下 / 向上切换候选，`Enter` 确认选中的候选，`Ctrl-e` 关闭菜单。没有选中的候选时 Enter 换行，让 `nvim-autopairs` 处理括号内换行，同时补齐 `()`、`[]`、`{}` 和引号。启用内置文件类型缩进，C 默认 2 空格，C++、Java、Python 默认 4 空格，项目 EditorConfig 可覆盖。 [nvim-autopairs](https://github.com/windwp/nvim-autopairs)

## 模板

用 `BufNewFile` 按扩展名匹配 `*.cpp`、`*.py`、`*.java`。例如打开尚不存在的 `Hello.java` 时，在空缓冲区自动插入一次模板，并把光标移到入口函数体内。已有文件（包括空文件）与未命名缓冲区保持原样。模板只写入缓冲区，支持一次撤销，保存由用户触发。C++ 以 [template.cpp](../../templates/template.cpp) 为唯一来源，包含常用标准头文件，例如 `<iostream>`、`<vector>`、`<algorithm>` 和 `<string>`，并保留 `using namespace std;`、`main` 和 `return 0;`。新建 C++ 文件后进入插入模式，输入从 `main` 函数体的四个前导空格之后开始。Python 提供 `main()`、可编辑的 `pass` 和 `if __name__ == "__main__":`。Java 提供 `public class` 与 `public static void main(String[] args)`，类名取当前文件名去掉扩展名后的部分。Java 文件名不符合首版支持的 ASCII Java 类名规则时，提示改用合法文件名。C 默认只配置补全、缩进和运行。模板缺失时提示并保留缓冲区内容。

## 编译与运行

启动前确认当前缓冲区是有路径的受支持文件，并保存修改；保存失败时终止。工作目录固定为源码目录。命令用参数数组传入，每次任务使用独立缓存目录放置产物。编译和语法检查用异步进程，失败时显示输出；只有本次编译成功才启动终端进程。终端保留输出并支持标准输入。同一缓冲区已有任务时提示等待，避免并发重复启动。

| 文件 | `<leader>b` | `<leader>r` |
| --- | --- | --- |
| C | Homebrew `gcc-N`，`-std=c17 -Wall -Wextra` | 编译成功后运行本次产物 |
| C++ | Homebrew `g++-N`，`-std=c++17 -Wall -Wextra` | 编译成功后运行本次产物 |
| Java | `javac -d <产物目录> <源码>` | 编译后执行 `java -cp <产物目录> <类名>` |
| Python | 用选定解释器执行 `py_compile`，将字节码显式写入缓存目录 | 用同一解释器直接运行当前脚本 |

通过 `brew --prefix gcc` 找到公式安装位置，从其 `bin/` 选择同一主版本的 `gcc-N` 和 `g++-N`。本机已检测到 `gcc-16` 和 `g++-16`。找不到配对工具时提示 `brew install gcc`；无 Clang 回退。运行 Java 前验证 `java`、`javac` 来自可用 JDK。工具缺失或文件类型超出首版范围时显示具体原因，编辑与退出仍可使用。清理缓存中的历史任务产物时保留正在执行的任务目录。

## 首次启动与检查

在能访问 GitHub 的终端启动 `nvim`，由 `vim.pack` 下载插件。安装语言工具后重启编辑器。

```sh
brew install gcc universal-ctags jdtls pyright
```

需要时设置 `JAVA_HOME=$(/usr/libexec/java_home -v 21)`。macOS 使用 Xcode 工具链提供的 clangd。打开 C/C++ 文件后，用 `:checkhealth vim.lsp` 确认 clangd 已附加。需要额外源码符号候选时，运行 `:NvimTags` 生成补全索引。打开 Java/Python 文件后，用 `:checkhealth vim.lsp` 确认语言服务器已附加，用 `:BlinkCmp status` 检查候选来源。 [Blink 安装文档](https://cmp.saghen.dev/installation)

Windows 和 Ubuntu 的配置、工具链和验收要求见 [跨平台设计](../cross-platform/ARCH.md)。
