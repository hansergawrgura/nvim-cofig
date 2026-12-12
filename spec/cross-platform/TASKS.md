# Cross-platform implementation checklist

Implementation approved.

1. [ ] Implement shared host and executable discovery. Validate the GNU compiler pair, Java discovery, and Python virtual environments on each platform.
2. [ ] Adapt the runner and Ctags refresh for native Windows paths, executable and index replacement behavior, and project directories containing spaces or Unicode.
3. [ ] Verify clangd, JDT LS, and Pyright launch through native Neovim. Check Windows launchers and verify that Pyright sees a package installed only in the chosen virtual environment.
4. [ ] Update the repository README, architecture and feature specs, and changelog. Document each requested shell's install, PATH, and launch examples.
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
