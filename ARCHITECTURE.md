# Neovim 配置架构

`init.lua` 负责基础选项、全局映射和模块加载。配置运行时只需要本仓库中的文件，插件由 `vim.pack` 按锁文件获取。

| 模块 | 职责 |
| --- | --- |
| `lua/config/completion.lua` | 初始化 Blink、自动括号配对和语言服务器 |
| `lua/config/tags.lua`、`blink_tags.lua` | 索引 C/C++ 源码符号，并转换为 Blink 候选 |
| `lua/config/templates.lua` | 在 `BufNewFile` 时读取仓库内的模板 |
| `lua/config/runner.lua` | 保存、编译、检查语法和启动终端进程 |
| `lua/config/tools.lua` | 按平台查找 GNU 编译器、JDK、Python 解释器和 LSP 启动入口 |
| `lsp/` | 按语言配置服务器、项目根和 Python 解释器 |
| `after/ftplugin/` | 按文件类型设置本地缩进 |
| `templates/` | C++、Python、Java 的入口模板 |

编辑器通过 LSP 获取语义候选，由 Blink 展示并确认。运行器独立选择本机工具链，以源码目录为工作目录，并把产物放在 Neovim 缓存中。配置规格见 [技术设计](spec/nvim/DESIGN.md)。

跨平台进程仍通过参数数组启动。Windows 使用原生可执行文件，通过 Node 启动 npm 安装的 Pyright，通过 Python 启动 Eclipse 的 JDT LS 脚本。参见 [跨平台方案](spec/cross-platform/ARCH.md)。
