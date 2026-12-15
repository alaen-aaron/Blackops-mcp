# PwnBox MCP Server — CLAUDE.md

## What This Server Does

PwnBox is a full penetration testing MCP server running on Kali Linux inside Docker. It wraps real Kali tools (nmap, sqlmap, nikto, wpscan, gobuster, ffuf, hydra, john, hashcat, searchsploit, enum4linux, etc.) as MCP tools that Claude Desktop can call directly through natural language.

## Architecture

```
Claude Desktop
    └── MCP Gateway (Docker)
            └── pentest-mcp-server (Kali Linux container)
                    ├── nmap / masscan
                    ├── sqlmap
                    ├── nikto / wpscan
                    ├── gobuster / dirb / ffuf
                    ├── hydra
                    ├── john / hashcat
                    ├── searchsploit
                    ├── enum4linux / smbclient
                    ├── whatweb / wafw00f / subfinder
                    └── Report generator
```

## Key Design Decisions

- **Base image**: `kalilinux/kali-rolling` — has all tools pre-packaged
- **Non-root user**: mcpuser (UID 1000) with sudoers for nmap/masscan only
- **No API keys required**: All tools are local binaries
- **Single-line docstrings**: Required by FastMCP to avoid gateway panic
- **Empty string defaults**: All params default to `""` not `None`
- **All tools return strings**: Formatted with emoji status indicators
- **subprocess.run with timeout**: Every command has a timeout to prevent hangs
- **Input sanitization**: `sanitize_target()` validates IPs/hostnames/URLs
- **Reports saved to `/tmp/pentest_reports/`**: Persistent within container session

## Tool Naming Convention

- `nmap_*` — All nmap variants (use `as_json=true` for structured JSON output)
- `gobuster_*` — Gobuster variants (dir, vhost, dns)
- `sqlmap_*` — SQLMap variants
- `commix_*` — Command injection (commix)
- `searchsploit_*` — ExploitDB tools
- `hydra_*` — Brute force variants (ssh, http, ftp, rdp, mysql)
- `impacket_*` — Impacket scripts (secretsdump, getnpusers)
- `*_scan` — General scanners (nikto, wpscan, masscan, dirb, nuclei, sslscan, testssl)
- `*_enum` — Enumerators (dns_enum, amass_enum, dnsx_enum, smbmap_enum, snmpwalk_enum, ldapsearch_enum, enum4linux_ng)
- `*_crack` — Password cracking tools (john, hashcat)
- `*_brute` — ncrack / medusa brute forcing
- `full_scan` — Automated full assessment (now includes nuclei)

## Adding New Tools

1. Add function to `pentest_server.py` with `@mcp.tool()` decorator
2. Use single-line docstring only
3. Default all params to `""` 
4. Call `sanitize_target()` for any target input
5. Use `run_cmd()` for all shell commands
6. Return formatted string with emoji prefix
7. Add tool name to `custom.yaml` catalog entry
8. Rebuild Docker image: `docker build -t pentest-mcp-server .`

## Timeout Guidelines

| Tool          | Recommended Timeout |
|---------------|---------------------|
| nmap_quick    | 120s                |
| nmap_full     | 600s                |
| nikto         | 180s                |
| gobuster      | 300s                |
| sqlmap        | 300s                |
| hydra         | 300s                |
| hashcat       | 300s                |
| nuclei        | 600s                |
| full_scan     | 900s+               |

## HTB-Specific Notes

- HTB targets are on the 10.10.10.x / 10.129.x.x range
- Always connect HTB VPN on HOST before running scans
- Docker container must have access to VPN interface
- Use `--network=host` in Docker run for VPN tunnel access
- Recommended workflow: nmap_quick → nmap_full → web/smb enum → exploit search

## Report Format

Reports are saved as `.txt` files in `/tmp/pentest_reports/` with format:
`{sanitized_target}_{YYYYMMDD_HHMMSS}.txt`

## Wordlist Paths in Container

```
/usr/share/wordlists/rockyou.txt         # Password cracking
/usr/share/dirb/wordlists/common.txt     # Web directory brute force
/usr/share/dirb/wordlists/common.txt     # Dirb default
/usr/share/seclists/                     # If seclists installed
```

## Common HTB Workflow Example

```
User: "Do a full recon on 10.10.10.5"
→ full_scan("10.10.10.5")

User: "Found Apache on port 80, find hidden dirs"
→ gobuster_dir("http://10.10.10.5")

User: "Found /login.php, test for SQLi"
→ sqlmap_scan("http://10.10.10.5/login.php?id=1")

User: "Check known CVEs on this box"
→ nuclei_scan("http://10.10.10.5")

User: "Got creds admin:password123, crack this hash $6$xyz..."
→ hash_identify("$6$xyz...")
→ john_crack("/tmp/hash.txt", format="sha512crypt")

User: "Generate a report for this box"
→ generate_report("10.10.10.5", findings="...", severity="high")
```

## opencode Compatibility

opencode spawns this MCP server directly over stdio (no Docker MCP Toolkit /
custom.yaml needed). The included `opencode.json` registers it as a local MCP
server:

```json
"mcp": {
  "pentest-mcp": {
    "type": "local",
    "command": ["docker", "run", "--rm", "-i", "--network=host", "pentest-mcp-server:latest"],
    "enabled": true
  }
}
```

- `-i` keeps stdio attached; `--network=host` exposes the HTB VPN tunnel.
- A `pentester` agent and a `/pentest <target>` command live under `.opencode/`.
- Any output written to stdout other than the MCP protocol breaks the bridge —
  keep logging on stderr (already done via `logging.basicConfig(stream=sys.stderr)`).
- Restart opencode after editing config (it is not hot-reloaded).
