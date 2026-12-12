# Repository Guidelines

## Overview

This repository contains a standalone Neovim configuration for editing and running single-file C, C++, Java, and Python programs.

## Setup

Use Neovim 0.12 or later. See the cross-platform setup and verification notes for macOS, Ubuntu, and native Windows. Follow the dependency and installation instructions in [README.md](README.md).

## Commands

Run `nvim --headless '+qa!'` to check startup. Use `:checkhealth vim.lsp` and `:BlinkCmp status` in a language buffer to inspect completion. Try `:LocalBuild` and `:LocalRun` on a small source file to verify runner changes.

## Structure

`init.lua` loads the configuration. Put shared logic in `lua/config/`, language servers in `lsp/`, filetype settings in `after/ftplugin/`, and new-file templates in `templates/`. Keep documentation and the feature specification under version control.

## Workflow

Update the [feature specification](spec/nvim/PROPOSAL.md) before implementing behavior changes. Update the Unreleased section in [CHANGELOG.md](CHANGELOG.md) for features, fixes, structural changes, and milestones. Use atomic Conventional Commits with a short Chinese subject and the global Codex co-author trailer.

## Boundaries

Use GNU GCC for C and C++ builds and clangd for editor analysis. Keep compiler artifacts, editor state, credentials, and local virtual environments outside tracked files.

## References

See [ARCHITECTURE.md](ARCHITECTURE.md), [the user guide](README.md), and [the implementation checklist](spec/nvim/TASK.md).
