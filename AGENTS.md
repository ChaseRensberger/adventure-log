# Agent Guidelines for adventure-log

## Project Overview
Neovim plugin for quest/todo management using nui.nvim UI components. Written in Lua with VimL plugin wrapper.

## Build/Test/Lint
- No build system configured yet
- No test framework configured yet
- Manual testing: `:source plugin/adventure-log.vim` then `:AdventureLog` in Neovim

## Code Style

### Module Structure
- Use module pattern: `local M = {}` ... `return M`
- Group imports at top: external deps (nui) first, then internal modules
- Module-level state as local variables after imports

### Naming
- snake_case for functions, variables, file names
- Public functions: `M.function_name()`
- Module-scoped state: lowercase `local variable_name`

### Formatting
- No comments ever
- Tabs for indentation
- No trailing whitespace
- Empty line before `return M`

### Error Handling
- Use `vim.notify()` with appropriate log levels (INFO, WARN, ERROR)
- Guard against nil/invalid buffers and windows before operations
