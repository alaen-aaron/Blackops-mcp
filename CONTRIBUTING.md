# Contributing to BlackOps MCP

Thanks for wanting to make BlackOps MCP better! This guide covers how to add tools, match the project's conventions, and get a PR merged.

## Ground rules

- **Authorized testing only.** Do not contribute tooling whose only purpose is unauthorized access, credential theft against real third parties, or mass exploitation.
- Keep every tool a thin, well-behaved wrapper around a local Kali binary. No API keys, no external services, no telemetry.
- One pull request per feature or fix. Use clear commit messages.

## Development setup

```bash
git clone https://github.com/alaen-aaron/Blackops-mcp.git
cd Blackops-mcp
docker build -t pentest-mcp-server:latest .
make test
```

Run the server locally over stdio with `make run`, or drop into the image with `make shell`.

## Adding a new tool

1. **Add the function** to `pentest_server.py` decorated with `@mcp.tool()`:

   ```python
   @mcp.tool()
   async def mytool_scan(target: str = "", timeout: str = "") -> str:
       """One-line description of what this tool does."""
       ok, err = sanitize_target(target)
       if not ok:
           return f"❌ {err}"
       ...
       return f"✅ ..."
   ```

2. **Single-line docstring only** — FastMCP requires it and multi-line docstrings break some clients.
3. **Default every parameter to `""`** — not `None`.
4. **Sanitize targets** with `sanitize_target()` before using them in commands.
5. **Run commands through `run_cmd()`** (or `run_cmd_raw()` when you need raw output) so timeouts and logging apply.
6. **Return a formatted string** with an emoji status prefix (`✅`, `❌`, `⚠️`).
7. **Register the tool** in `custom.yaml` under the `tools:` list so the Docker MCP Toolkit catalog stays in sync.
8. **Document it** in the tool catalog section of `README.md` (and `CHANGELOG.md` if user-facing).
9. **Keep tool naming consistent** — see the conventions in `CLAUDE.md` (`nmap_*`, `gobuster_*`, `*_scan`, `*_enum`, `*_crack`, etc.).
10. Rebuild and smoke-test: `docker build -t pentest-mcp-server:latest . && make run`.

## Timeouts

Every command must have a timeout. When adding a tool, pick a sensible one from the table in `README.md` rather than letting a scan hang forever.

## Code style

- Python 3.11, standard library where possible.
- Keep imports at the top and grouped.
- Prefer `shlex` quoting / `sanitize_target()` over hand-rolled string concatenation.
- Don't write to stdout — logging goes to stderr so the MCP stdio bridge stays clean.

## Submitting a pull request

1. Fork the repo and create a feature branch: `git checkout -b feat/my-tool`.
2. Make your change, update docs, and ensure `make test` and CI pass.
3. Commit with a clear message, push, and open a PR describing what the tool does and how you tested it.

## Reporting issues

- Bug reports: open a GitHub issue with the tool name, input, and expected vs. actual behaviour.
- Security issues or accidental secret exposure: follow [SECURITY.md](SECURITY.md) instead of opening a public issue.

## License

By contributing, you agree that your contributions are licensed under the [MIT License](LICENSE).
