# 跨平台安装

使用 Neovim 0.12 或更新版本和 Git。确认 `nvim --version`，用 `:echo stdpath('config')` 确认配置目录。有现有配置时先备份，再将仓库克隆到该目录。[Neovim 安装](https://github.com/neovim/neovim/blob/master/INSTALL.md)

## Windows 11 x64

1. 安装原生 Neovim、Git、Python 3、Node.js 和 JDK 21 或更新版本，并将工具的可执行文件目录加入 Windows 用户 PATH。
2. 安装 MSYS2 后，打开 **UCRT64** 终端安装 GCC 和 clangd。将 UCRT64 的 `bin` 目录（默认 `C:\msys64\ucrt64\bin`）加入 Windows 用户 PATH。从常用的 CMD 或 PowerShell 启动 Neovim。可选的 Universal Ctags 也需要通过 PATH 找到 `ctags.exe`。 [MSYS2 环境](https://www.msys2.org/docs/environments/)

   ```sh
   pacman -S --needed mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-clang-tools-extra
   ```

3. 从 Eclipse 下载并解压 JDT LS。将 `JDTLS_HOME` 设为包含 `bin` 和 `plugins` 的发行目录，将 `JAVA_HOME` 设为 JDK 根目录。安装 Pyright 时可运行 `npm.cmd install -g pyright`，确保 npm 的全局可执行文件目录（默认 `%APPDATA%\npm`）在 PATH。配置会调用 Node 和 Pyright 的 JavaScript 入口。 [Eclipse JDT LS](https://github.com/eclipse-jdtls/eclipse.jdt.ls) · [Pyright 安装](https://microsoft.github.io/pyright/#/installation)

环境变量可以在 Windows 的用户环境变量设置中统一配置，保存后打开新终端。也可以在当前会话设置，路径按实际安装位置替换。

| Shell | 临时设置 JDT LS | 克隆到默认目录 |
| --- | --- | --- |
| CMD | `set "JDTLS_HOME=C:\Tools\jdtls"` | `git clone https://github.com/hansergawrgura/nvim-cofig.git "%LOCALAPPDATA%\nvim"` |
| Windows PowerShell 5.1 | `$env:JDTLS_HOME = 'C:\Tools\jdtls'` | `git clone https://github.com/hansergawrgura/nvim-cofig.git "$env:LOCALAPPDATA\nvim"` |
| PowerShell 7.x | `$env:JDTLS_HOME = 'C:\Tools\jdtls'` | `git clone https://github.com/hansergawrgura/nvim-cofig.git "$env:LOCALAPPDATA\nvim"` |

每个终端都可用 `where.exe gcc`、`where.exe clangd`、`where.exe node` 和 `where.exe pyright-langserver` 检查 PATH。Windows 的 Python 虚拟环境解释器位于 `.venv\Scripts\python.exe`。

## Ubuntu 24.04 LTS

安装工具链，Neovim 如果低于 0.12，请使用上游发行包。按所需的终端安装 Zsh 或 Fish。

```sh
sudo apt update
sudo apt install build-essential clangd universal-ctags git python3 python3-venv openjdk-21-jdk nodejs npm
```

为 Pyright 使用用户可写的 npm 全局前缀，例如运行 `npm install --global --prefix "$HOME/.local" pyright`，再将 `$HOME/.local/bin` 加到 PATH。下载并解压 Eclipse JDT LS，设置 `JDTLS_HOME` 为发行目录。可按需设置 `JAVA_HOME`。

- **Bash / Zsh**：在对应的 shell 配置中加入 `export PATH="$HOME/.local/bin:$PATH"` 和 `export JDTLS_HOME="$HOME/tools/jdtls"`。
- **Fish**：在当前会话运行 `fish_add_path "$HOME/.local/bin"` 和 `set -gx JDTLS_HOME "$HOME/tools/jdtls"`。将第二条写入 Fish 配置即可在后续会话自动设置。

默认配置目录可用 `git clone https://github.com/hansergawrgura/nvim-cofig.git "$HOME/.config/nvim"`。使用了 `XDG_CONFIG_HOME` 时，以 Neovim 报告的配置目录为准。

## macOS

按 [README](../README.md) 的 Homebrew 步骤安装。C/C++ 使用 Homebrew GCC，编辑器分析使用 Xcode 的 clangd。

## 启动检查

运行 `nvim` 并打开一个对应语言的源文件。用 `:checkhealth config` 检查工具路径，用 `:checkhealth vim.lsp` 检查服务器是否附加，用 `:BlinkCmp status` 检查补全来源。随后用 `Space b` 编译或检查，用 `Space r` 运行。需要源码符号索引时执行 `:NvimTags`。检查平台验收进度见 [测试记录](../spec/cross-platform/TASKS.md)。
