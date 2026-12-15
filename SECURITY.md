# Security Policy

## Authorized use only

BlackOps MCP wraps offensive security tooling. **You may use it only against systems you own or have explicit, written permission to test.** Hack The Box machines are authorized targets within the HTB platform; any other target requires authorization from its owner.

Unauthorized use of these tools may violate computer fraud and abuse laws (e.g., CFAA, Computer Misuse Act) and is strictly prohibited. The maintainers accept no liability for misuse or damage caused by this project.

## What this project does to stay safe

- Runs inside a Docker container as non-root user `mcpuser`.
- Grants sudo only to raw-socket network tools (`nmap`, `masscan`, `arp-scan`).
- Sanitizes target inputs and runs commands with bounded timeouts.
- Makes no outbound calls to third-party services and stores no API keys.
- Keeps engagement data and reports out of the repository via `.gitignore`.

## Reporting a vulnerability

If you find a security issue in this project's code or configuration:

1. **Do not open a public issue.**
2. Email the maintainer at `alaenjoshvas@gmail.com` with:
   - a description of the issue,
   - steps to reproduce,
   - potential impact.
3. Please allow reasonable time for a fix before public disclosure.

Do not include real credentials, engagement data, or third-party target information in reports.

## Secrets and engagement data

- Never commit API keys, tokens, customer data, or bug-bounty engagement artifacts.
- `bugbounty/`, `reports/`, `.env*`, and key files are ignored by `.gitignore` — keep it that way.
- If you accidentally publish sensitive material, rotate the affected credentials immediately and contact the maintainer.
