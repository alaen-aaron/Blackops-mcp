# Changelog

All notable changes to BlackOps MCP are documented here. This project uses [Semantic Versioning](https://semver.org/).

## [1.0.0] — 2026-12-15

First public release.

### Added
- 68 MCP tools covering recon, web scanning, SQL/command injection, network-services enumeration, exploitation, password cracking, automation, and utilities.
- FastMCP server (`pentest_server.py`) with target sanitization, shell-safe quoting, per-command timeouts, and report generation.
- Docker image based on `kalilinux/kali-rolling` with ~60 preinstalled tools, non-root `mcpuser`, and opt-in Metasploit (`INSTALL_MSF=true`).
- Structured JSON output for `nmap_quick` and `nmap_full` via `as_json=true` (XML-parsed).
- opencode integration: `opencode.json`, `pentester` agent, and `/pentest` command.
- Docker MCP Toolkit catalog (`custom.yaml`) with all 68 tools.
- Stdio launchers for POSIX (`mcp_pentest.sh`) and Windows (`mcp_pentest.cmd`).
- Professional docs: `README.md`, `CONTRIBUTING.md`, `SECURITY.md`, `CLAUDE.md`, `LICENSE` (MIT).
- `Makefile`, `.dockerignore`, `.gitignore`, and GitHub Actions CI (lint + Docker build).

### Security
- Added `.gitignore` rules excluding `bugbounty/`, `reports/`, `.env*`, and key material.
