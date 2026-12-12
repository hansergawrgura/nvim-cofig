# Cross-platform Neovim support

**Status:** Approved for implementation.

## Goal

Use one checkout of this configuration on Windows, Ubuntu, and macOS for the existing C, C++, Java, and Python workflows. A user should be able to open Neovim from any shell in the support matrix and use the same templates, completion, keyboard shortcuts, and single-file build and run commands.

## Proposed support matrix

| Platform | Launch shells | Initial validation target |
| --- | --- | --- |
| Native Windows | Command Prompt (`cmd.exe`), Windows PowerShell 5.1 (`powershell.exe`), and current stable PowerShell 7.x (`pwsh.exe`) | Windows 11 x64 |
| Linux | Bash, Zsh, and Fish | Ubuntu 24.04 LTS x64. Other Linux distributions may work with compatible tools on PATH. |
| macOS | Existing setup | Regression check on the current Mac |

“Old PowerShell” means Windows PowerShell 5.1 for this feature. Neovim 0.12 or later is the common baseline. Native Windows support includes launching and running programs from Command Prompt and both PowerShell editions. WSL, older PowerShell releases, and detailed setup for Linux distributions besides Ubuntu are outside the initial support matrix. [PowerShell editions](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_powershell_editions)

## User requirements

1. Document where to clone the repository, how to install dependencies, how each shell inherits PATH, and how to troubleshoot missing executables. Windows supports native Neovim. MSYS2 supplies GNU compilers and may be used for toolchain installation.
2. Preserve Blink and its existing keys, language-aware completion, automatic pairs and indentation, new-file templates, and the existing save, quit, build, and run mappings.
3. Use four spaces for C++ indentation and the C++ template, including when pressing Tab.
4. Use GNU GCC and G++ for builds on every platform. Use clangd for C/C++ completion, JDT LS for Java, and Pyright for Python.
5. Save modified files before build or run, compile before executing C/C++ and Java, and report failures without executing stale outputs. Python syntax checking leaves the script's top-level code unexecuted.
6. Support interactive standard input and paths with spaces and non-ASCII characters. Missing language tools should leave editing usable and give users a concrete way to diagnose the missing dependency.

## Acceptance

Every requested shell must launch the supported Neovim release and pass a build-and-run smoke check. The platform-level suite must cover the four languages, real completion candidates, templates, named file save and quit, and an interactive program. A requested platform or shell counts as verified only after execution there. Record the platform, shell versions, and any verification gaps.
