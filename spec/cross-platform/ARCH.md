# Cross-platform technical design

## Platform and process handling

Detect the OS through Neovim's host APIs. Use `vim.fs` and `vim.fn.stdpath()` for config, cache, and project paths. Document the native config locations, usually `%LOCALAPPDATA%\nvim` on Windows and `~/.config/nvim` on Unix systems. The installed Neovim executable determines the actual path. [Neovim startup and standard paths](https://neovim.io/doc/user/starting/)

Keep shared Lua modules and use platform-specific executable discovery in a single place. Start tool processes with argument arrays and an explicit working directory. The shell the user launched Neovim from supplies PATH and environment variables. Build commands, language-server requests, and program execution do not depend on shell syntax. Leave Neovim's shell setting available for normal shell commands. Use native executables where available. If a Windows tool is distributed as a batch launcher, prefer invoking its interpreter and installed entry point directly, or isolate the verified launcher invocation from user shell settings.

## Tool discovery

| Component | Proposed resolution |
| --- | --- |
| GNU C/C++ | macOS keeps the Homebrew GCC pair and its versioned paths. Ubuntu uses GNU `gcc` and `g++` on PATH, typically from `build-essential`. Windows uses native MSYS2 UCRT64 `gcc.exe` and `g++.exe`. Document adding the UCRT64 `bin` directory to Windows user PATH so all three Windows shells can find the compiler and its runtime DLLs. |
| clangd and Ctags | Discover `clangd` and Universal Ctags as native tools. Preserve `:NvimTags` as an optional source index. |
| Java | Resolve `java` and `javac` together from a valid `JAVA_HOME` or PATH. Use a suitable JDK for JDT LS and keep per-project server workspace data in the Neovim cache. |
| Python | Resolve active `VIRTUAL_ENV`, then project `.venv`, then platform Python. Use `Scripts\python.exe` in Windows virtual environments and `bin/python` on Unix. Use the same interpreter for Pyright and the run commands. Recognize Windows Python installation aliases only when they launch a working interpreter. |

Use the same compiler flags across platforms. A Windows C/C++ build produces a native `.exe` and launches that file directly. Scope compiler and interpreter lookup to discovered executables. Keep build products isolated per invocation, and retain their current cleanup behavior. [MSYS2 environments](https://www.msys2.org/docs/environments/)

## Installation and diagnostics

The README will provide per-platform install and validation steps. On Ubuntu, document installing a supported upstream Neovim build when the distribution package is older than 0.12. On Windows, document PATH setup for Command Prompt, Windows PowerShell 5.1, and PowerShell 7.x. For Ubuntu, cover Bash, Zsh, and Fish separately where environment setup differs. Dependency installation is an explicit setup step. Startup checks and existing health commands report the resolved tools or their missing dependencies.

## Compatibility checks

Validate Windows process launch and terminal input with native Neovim. Cover Windows launcher shims for JDT LS and Pyright, source and cache paths with spaces and Unicode, and Ctags index replacement on Windows. Retain the existing fallback to buffer candidates when a language server is unavailable.

C++ filetype settings expand Tab to four spaces. The bundled C++ template uses the same indentation, and its insertion cursor follows the template indentation.
