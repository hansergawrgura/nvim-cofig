# Cross-platform implementation checklist

Implementation approved.

1. [x] Implement shared host and executable discovery. Exercise compiler, Java, and Python discovery on macOS and with Windows and Linux fixtures.
2. [x] Adapt the runner and Ctags refresh for native Windows paths, executable and index replacement behavior, and project directories containing spaces or Unicode.
3. [ ] Verify clangd, JDT LS, and Pyright launch through native Neovim. Check Windows launchers and verify that Pyright sees a package installed only in the chosen virtual environment.
4. [x] Update the repository README, architecture and feature specs, and changelog. Document each requested shell's install, PATH, and launch examples.
5. [ ] Run platform-level integration checks and per-shell smoke checks. Record actual results and unverified cases.

## Review checklist

| Coverage | Check |
| --- | --- |
| Shell matrix | Launch from Windows Command Prompt, Windows PowerShell 5.1, PowerShell 7.x, Ubuntu Bash, Ubuntu Zsh, and Ubuntu Fish. Build and run an interactive C or C++ program in each shell. |
| Languages | On each platform, build or check and run C, C++, Java, and Python. Verify a deliberate compile error blocks execution and Python syntax checking does not run the script. |
| Completion | Exercise real Blink candidates from C/C++ clangd, Java JDT LS, and Python Pyright. Check optional Ctags candidates and the fallback when a server is missing. |
| Editing | Check save and quit mappings, Tab and Shift-Tab selection, Enter confirmation and normal newline, automatic pairs, four-space C++ indentation, and all three new-file templates. |
| Paths and artifacts | Test a directory containing spaces and Unicode, Windows file extensions, terminal standard input, and product placement outside the source directory. |
| macOS regression | Check that Homebrew GCC discovery, C++ template insertion, and the existing Blink flow continue working. |


## Verification record

| Environment | Result |
| --- | --- |
| macOS, Neovim 0.12.6 | Ran all four languages in a directory containing spaces and Unicode. Verified C program input, Ctags index replacement, and real Blink candidates from clangd, JDT LS, and Pyright. The C++ template starts at four spaces and Tab adds four more. |
| Windows and Linux discovery fixtures | Passed GNU executable lookup and virtual environment checks. The Windows fixture also validated a Pyright npm shim path, a JDT LS distribution path with spaces, and fallback to the Python launcher when an alias fails. |
| Native Windows 11 and Ubuntu 24.04 | End-to-end and per-shell checks pending. This environment has no Windows runner or active Ubuntu instance. |
