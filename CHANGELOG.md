# Changelog

## [Unreleased]

### Added

- 为 Windows 和 Ubuntu 增加 GNU 工具链、语言服务器和运行器的兼容配置。
- 添加 `Space w` 保存当前文件。
- 配置 Neovim 的 C、C++、Java 和 Python 补全、括号配对、自动缩进及单文件构建和运行。
- 为新建的 C++、Java 和 Python 文件自动插入入口模板。
- 锁定 Blink 和括号配对插件的已验证版本。
- 接入 clangd，为 C 和 C++ 提供成员语义补全。

### Changed

- C++ 编辑与模板统一使用四空格缩进。
- 将配置、模板、使用指南和功能规范纳入独立仓库。
- C++ 模板使用常用的标准库头文件。
- 调整 Blink 补全菜单的布局、选中态和文档浮窗，使用 Tab 和 Shift-Tab 切换候选，Enter 确认。

### Fixed

- 新建 C++ 文件时从 `main` 函数体的两个空格之后开始输入。
