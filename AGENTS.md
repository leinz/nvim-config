# AGENTS.md

## Project overview

This is configuration for Neovim.

## Agent Instructions

- Configure Neovim with privacy as a hard requirement: no telemetry, analytics, remote logging, cloud AI/completion, or uploading of file names, paths, buffer contents, diagnostics, snippets, or project metadata. Prefer local-only LSPs, formatters, linters, search, and explicit/manual installs; exclude anything that may contact third-party services unless clearly disabled and documented.
- Exception: CodeCompanion (`lua/plugins/ai.lua`, `lua/config/ai.lua`) may use cloud AI providers, but it must stay off by default and only load after an explicit opt-in on each Neovim start (`:AIEnable`, `nvim +AIEnable`, or `NVIM_AI=1`).
- Do not commit unless explicitly asked.
- Use `rg` for searching.

