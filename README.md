<div align="center">

# BlackOps MCP

**Full-scope penetration testing as an MCP server — 68 real Kali Linux tools, one Docker container, zero API keys.**

[![CI](https://github.com/alaen-aaron/Blackops-mcp/actions/workflows/ci.yml/badge.svg)](https://github.com/alaen-aaron/Blackops-mcp/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Python 3.11+](https://img.shields.io/badge/Python-3.11%2B-blue?logo=python&logoColor=white)](pentest_server.py)
[![Docker](https://img.shields.io/badge/Docker-ready-2496ED?logo=docker&logoColor=white)](Dockerfile)
[![MCP](https://img.shields.io/badge/MCP-FastMCP-8A2BE2)](https://modelcontextprotocol.io)
[![Tools](https://img.shields.io/badge/tools-68-brightgreen)](#-tool-catalog)
[![Platform](https://img.shields.io/badge/platform-Kali%20Linux-557C94?logo=kali-linux&logoColor=white)](https://www.kali.org)

[Features](#-features) · [Architecture](#-architecture) · [Tool Catalog](#-tool-catalog) · [Quick Start](#-quick-start) · [Usage](#-usage) · [Security](#️-security--legal)

</div>

---

BlackOps MCP (engine name: **PwnBox**) is a [Model Context Protocol](https://modelcontextprotocol.io) server that exposes a full Kali Linux penetration-testing toolchain to AI clients such as **opencode**, **Claude Desktop**, and **Claude Code**. Ask in natural language — the model picks and calls the right tool.

```text
"Scan 10.10.10.5 for open ports"
→ nmap_quick("10.10.10.5", as_json="true")

"Found /login.php — test it for SQL injection"
→ sqlmap_scan("http://10.10.10.5/login.php?id=1")

"Run nuclei against http://10.10.10.5"
→ nuclei_scan("http://10.10.10.5")

"Crack this hash $6$xyz..."
→ hash_identify("$6$xyz...") → john_crack("/tmp/hash.txt", format="sha512crypt")
```

Everything runs locally inside an isolated Kali Linux container. No API keys, no external services, no telemetry.

---

## ✨ Features

- **68 battle-tested tools** — recon, web fuzzing, SQL/command injection, network-services enumeration, exploitation, password cracking, and reporting.
- **One-command Docker build** — `kalilinux/kali-rolling` with every binary preinstalled and a clean Python virtualenv.
- **Structured output** — `nmap_quick` and `nmap_full` support `as_json=true` for machine-readable, XML-parsed results.
- **AI-client native** — ships with `opencode.json`, a `pentester` agent, a `/pentest` command, and `custom.yaml` for the Docker MCP Toolkit (Claude Desktop).
- **Security-conscious** — non-root `mcpuser`, sudo limited to raw-socket scanners (`nmap`, `masscan`, `arp-scan`), target input sanitization on every tool, and per-command timeouts.
- **Optional heavy hitters** — Metasploit is opt-in via a build argument to keep the default image lean.
- **Full automation** — `full_scan` chains port discovery, web scanning, vulnerability checks, and nuclei in one call; `generate_report` produces a structured report.
- **Persistent workflow helpers** — launchers for Windows (`mcp_pentest.cmd`) and POSIX shells (`mcp_pentest.sh`).

---

## 🏗 Architecture

```mermaid
flowchart LR
    U[You] --> AI[AI Client<br/>opencode · Claude Desktop · Claude Code]
    AI -->|MCP over stdio| S["BlackOps MCP Server<br/>FastMCP · Python 3.11"]
    subgraph D["Docker · kalilinux/kali-rolling"]
        S --> R[Recon<br/>nmap · masscan · httpx · subfinder]
        S --> W[Web<br/>nikto · gobuster · ffuf · feroxbuster]
        S --> I[Injection<br/>sqlmap · commix]
        S --> N[Network Services<br/>enum4linux · smbmap · ldap · snmp]
        S --> E[Exploitation<br/>nuclei · searchsploit · impacket · msfvenom]
        S --> C[Cracking<br/>john · hashcat]
        S --> A[Automation<br/>full_scan · reports]
    end
    D -->|--network=host| T[Authorized Target<br/>HTB / local lab]
```

**Stack**

| Layer | Choice |
|---|---|
| Protocol | [Model Context Protocol](https://modelcontextprotocol.io) via `mcp[cli]` (FastMCP) |
| Runtime | Python 3.11 inside `kalilinux/kali-rolling` |
| Transport | stdio |
| Isolation | Docker, non-root `mcpuser` (UID 1000) |
| Network | `--network=host` for HTB VPN / lab reachability |
| Reports | `/tmp/pentest_reports/` inside the container |

---

## 🧰 Tool Catalog

68 tools across 8 categories.

### Recon (19)

| Tool | Description |
|---|---|
| `nmap_quick` | Fast top-100 port scan. `as_json=true` for structured output. |
| `nmap_full` | Full-port scan with service/version detection and default scripts. `as_json=true`. |
| `nmap_udp` | UDP scan on common ports. |
| `nmap_vuln` | Vulnerability scripts (`--script vuln`). |
| `nmap_os` | OS detection. |
| `nmap_script` | Run a custom NSE script category (e.g. `smb-enum-shares`, `http-headers`). |
| `masscan_scan` | Ultra-fast port discovery. |
| `arp_scan` | Discover live hosts on a local subnet. |
| `whois_lookup` | WHOIS lookup for a domain or IP. |
| `dns_enum` | Enumerate A, MX, NS, TXT, CNAME, SOA records. |
| `subfinder_scan` | Passive subdomain discovery. |
| `amass_enum` | Passive subdomain enumeration with Amass. |
| `dnsx_enum` | Fast DNS record enumeration with `dnsx`. |
| `httpx_probe` | HTTP(S) probing: status, title, tech, server headers. |
| `theharvester_osint` | Email, host, and subdomain OSINT harvesting. |
| `whatweb_scan` | Web technology / CMS fingerprinting. |
| `wafw00f_scan` | WAF detection. |
| `sslscan_tls` | TLS/SSL configuration scan. |
| `testssl_scan` | Deep TLS/SSL audit with `testssl.sh`. |

### Web Scanning (10)

| Tool | Description |
|---|---|
| `nikto_scan` | Web server vulnerability scanner. |
| `dirb_scan` | Directory brute force with `dirb`. |
| `dirsearch_scan` | Web path discovery with `dirsearch`. |
| `gobuster_dir` | Directory fuzzing with Gobuster. |
| `gobuster_vhost` | Virtual host discovery. |
| `gobuster_dns` | DNS subdomain brute force. |
| `feroxbuster_scan` | Recursive content discovery. |
| `ffuf_fuzz` | URL fuzzer — use `FUZZ` as the placeholder. |
| `arjun_params` | Discover hidden HTTP parameters. |
| `wpscan_scan` | WordPress security audit. |

### SQL & Command Injection (4)

| Tool | Description |
|---|---|
| `sqlmap_scan` | Detect SQL injection and dump databases. |
| `sqlmap_dump` | Dump a specific database or table. |
| `sqlmap_shell` | Attempt OS file read and DBA privilege check. |
| `commix_scan` | Detect command injection. |

### Network Services & Credentials (15)

| Tool | Description |
|---|---|
| `enum4linux_scan` | SMB users, shares, and groups. |
| `enum4linux_ng` | Modern JSON-capable SMB enumeration. |
| `smb_list` | List SMB shares with `smbclient`. |
| `smbmap_enum` | Enumerate SMB share permissions. |
| `nfs_showmount` | Discover NFS exports. |
| `snmpwalk_enum` | Walk the SNMP MIB tree. |
| `ldapsearch_enum` | Enumerate an LDAP directory (anonymous bind if no creds). |
| `redis_scan` | Check for open / unauthorized Redis. |
| `hydra_ssh` | SSH credential brute force. |
| `hydra_http` | HTTP form brute force. |
| `hydra_ftp` | FTP brute force. |
| `hydra_rdp` | RDP brute force. |
| `hydra_mysql` | MySQL brute force. |
| `ncrack_brute` | Brute force a service with Ncrack (`ssh`, `ftp`, `rdp`, `mysql`, `http`). |
| `medusa_brute` | Brute force a service with Medusa (`ssh`, `ftp`, `smtp`, `mysql`, `rdp`). |

### Exploitation (8)

| Tool | Description |
|---|---|
| `searchsploit_search` | Search ExploitDB. |
| `searchsploit_detail` | View full exploit code by EDB ID. |
| `searchsploit_copy` | Copy an exploit to `/tmp`. |
| `nuclei_scan` | Template-based vulnerability scanning with Nuclei. |
| `msfvenom_payload` | Generate an exploit payload with `msfvenom`. |
| `evil_winrm` | Connect to a WinRM shell with Evil-WinRM. |
| `impacket_secretsdump` | Dump password hashes with Impacket. |
| `impacket_getnpusers` | AS-REP roastable user discovery. |

### Password Cracking (3)

| Tool | Description |
|---|---|
| `hash_identify` | Identify a hash type. |
| `john_crack` | Crack hashes with John the Ripper. |
| `hashcat_crack` | CPU cracking with Hashcat. |

### Automation & Reporting (4)

| Tool | Description |
|---|---|
| `full_scan` | Complete automated assessment: port scan + web + vuln + nuclei. |
| `generate_report` | Generate a structured pentest report for a target. |
| `list_reports` | List all saved reports. |
| `read_report` | Read a saved report by filename. |

### Utilities (5)

| Tool | Description |
|---|---|
| `ping_host` | Ping test with latency. |
| `traceroute_host` | Trace the network route to a host. |
| `curl_request` | Make an HTTP request and return the response. |
| `netcat_banner` | Grab a service banner with netcat. |
| `list_tools` | List every tool with descriptions. |

---

## 🚀 Quick Start

### Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (or Docker Engine on Linux)
- For Hack The Box targets: connect your HTB VPN **on the host** before scanning
- Optional: `gh` CLI only if you plan to contribute

### 1. Build the image

```bash
git clone https://github.com/alaen-aaron/Blackops-mcp.git
cd Blackops-mcp
docker build -t pentest-mcp-server:latest .
```

> Heavyweight Metasploit is **off** by default. Enable it with:
>
> ```bash
> docker build --build-arg INSTALL_MSF=true -t pentest-mcp-server:latest .
> ```

### 2. Connect your AI client

#### opencode (recommended — zero extra setup)

The included `opencode.json` registers the server directly:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "experimental": { "mcp_timeout": 30000 },
  "mcp": {
    "pentest-mcp": {
      "type": "local",
      "command": ["docker", "run", "--rm", "-i", "--network=host", "pentest-mcp-server:latest"],
      "enabled": true
    }
  }
}
```

Start opencode from the repo folder — tools appear automatically. A `pentester` agent (`.opencode/agent/pentester.md`) and `/pentest <target>` command (`.opencode/command/pentest.md`) load automatically too.

> Restart opencode after config changes — it is not hot-reloaded.

#### Claude Desktop (Docker MCP Toolkit)

1. Enable the Docker MCP Toolkit in Docker Desktop settings.
2. Import the catalog entry from `custom.yaml` (contains all 68 tool definitions).
3. Restart Claude Desktop completely (Quit, not just close).

#### Claude Code / generic stdio

```bash
# POSIX
./mcp_pentest.sh

# Windows
mcp_pentest.cmd
```

### Optional: persist reports on the host

```bash
docker run --rm -i --network=host \
  -v "$PWD/reports:/tmp/pentest_reports" \
  pentest-mcp-server:latest
```

---

## 💡 Usage

### Hack The Box workflow

```text
1. full_scan("10.10.10.5")
   → Automated nmap + web + vuln + nuclei assessment

2. nmap_full("10.10.10.5", as_json="true")
   → Structured service inventory

3. gobuster_dir("http://10.10.10.5")
   → Hidden directories and endpoints

4. sqlmap_scan("http://10.10.10.5/login.php?id=1")
   → SQL injection detection and database dump

5. searchsploit_search("vsftpd 2.3.4")
   → Matching public exploits

6. generate_report("10.10.10.5", findings="...", severity="high")
   → Structured report saved to /tmp/pentest_reports/
```

### Recommended tool timeouts

| Tool | Timeout |
|---|---|
| `nmap_quick` | 120 s |
| `nmap_full` | 600 s |
| `nikto_scan` | 180 s |
| `gobuster_dir` | 300 s |
| `sqlmap_scan` | 300 s |
| `hydra_ssh` | 300 s |
| `hashcat_crack` | 300 s |
| `nuclei_scan` | 600 s |
| `full_scan` | 900 s+ |

### Wordlists inside the container

```text
/usr/share/wordlists/rockyou.txt        # Password cracking
/usr/share/dirb/wordlists/common.txt    # Web directory brute force
/usr/share/seclists/                    # Optional SecLists
```

---

## 📁 Project Structure

```text
Blackops-mcp/
├── pentest_server.py          # FastMCP server — 68 tools
├── Dockerfile                 # Kali Linux image + toolchain
├── requirements.txt           # Python dependencies
├── custom.yaml                # Docker MCP Toolkit catalog entry
├── opencode.json              # opencode MCP registration
├── mcp_pentest.sh / .cmd      # Stdio launchers
├── .opencode/
│   ├── agent/pentester.md     # Guardrailed pentest agent
│   └── command/pentest.md     # /pentest slash command
├── CLAUDE.md                  # Development conventions
├── CONTRIBUTING.md            # How to add tools
├── SECURITY.md                # Authorized-use & disclosure policy
├── CHANGELOG.md
├── Makefile                   # build / run / shell / test
└── .github/workflows/ci.yml   # Lint + Docker build CI
```

---

## 🛠 Development

```bash
make build     # docker build -t pentest-mcp-server:latest .
make run       # run the MCP server over stdio
make shell     # interactive shell inside the built image
make test      # compile-check the server
make clean     # remove the local image
```

> Prefer the `make` targets or the raw `docker build` command above; the `make`
> targets are thin wrappers around Docker.

### Adding a tool

1. Add a function to `pentest_server.py` decorated with `@mcp.tool()`.
2. Use a **single-line docstring** (required by FastMCP) and default every param to `""`.
3. Validate targets with `sanitize_target()` and run commands with `run_cmd()`.
4. Return a formatted string with an emoji status prefix.
5. Register the tool name in `custom.yaml`.
6. Add it to the catalog above, then rebuild: `docker build -t pentest-mcp-server:latest .`.

---

## 🛡️ Security & Legal

> [!WARNING]
> **Use only against systems you own or have explicit, written authorization to test.**
> Unauthorized scanning, exploitation, or brute forcing is illegal in most jurisdictions.
> Hack The Box machines are authorized targets within the HTB platform; everything else
> needs permission. The authors accept no liability for misuse.

- The container runs as non-root `mcpuser`; sudo is granted only to `nmap`, `masscan`, and `arp-scan`.
- Target inputs are sanitized; commands run with per-tool timeouts.
- No API keys, credentials, or telemetry are used or sent anywhere.
- See [SECURITY.md](SECURITY.md) for the full policy and disclosure process.

---

## 🤝 Contributing

Contributions are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first, keep tool changes aligned with the conventions in `CLAUDE.md`, and make sure CI passes.

---

## 📜 License

Released under the [MIT License](LICENSE) — for educational and authorized testing use only.

---

## 🙏 Acknowledgements

Built on the shoulders of [Kali Linux](https://www.kali.org), [Model Context Protocol](https://modelcontextprotocol.io), [FastMCP](https://github.com/modelcontextprotocol/python-sdk), and every open-source security tool packaged in the container: Nmap, Masscan, SQLMap, Nikto, WPScan, Gobuster, Feroxbuster, FFUF, Nuclei, Hydra, John the Ripper, Hashcat, Impacket, and more.

<div align="center">

**If BlackOps MCP helps your authorized testing, consider giving it a ⭐**

</div>

[![M8ven Verified](https://m8ven.ai/badge/mcp/alaen-aaron-blackops-mcp-gg8468?variant=verified&v=50cf9bc380b9a15fa7ff289ed052242d)](https://m8ven.ai/mcp/alaen-aaron-blackops-mcp-gg8468?s=readme)
