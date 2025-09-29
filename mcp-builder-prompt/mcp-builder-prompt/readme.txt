Kali Pentest MCP Server

Purpose
- Provide MCP tools to run nmap, nikto, sqlmap, wpscan, dirb, and searchsploit from a sandboxed Kali Docker container.

Tools
- nmap_scan: Run nmap with flags against a target
- nikto_scan: Scan a URL with nikto
- sqlmap_test: Test a URL/POST data with sqlmap
- wpscan_site: Scan WordPress site (supports API token)
- dirb_scan: Directory brute-force against a URL
- searchsploit_query: Search Exploit-DB

Prerequisites
- Docker Desktop with MCP Toolkit enabled
- Docker MCP CLI plugin (docker mcp)

Build
1) docker build -t kalipentest-mcp-server .

Run via MCP Gateway (Claude Desktop)
- Add image kalipentest-mcp-server:latest to your custom catalog entry.

Usage Examples (Claude prompts)
- "Run nmap_scan on 192.168.1.10 with -sV -T4"
- "Run nikto_scan for https://lab.local"
- "Try sqlmap_test -u 'https://app.local/vuln?id=1' --batch"

Security
- Runs as non-root
- No secrets stored in code
- Output truncated to 1MB; timeouts default 120s

Local Testing
- python3 kalipentest_server.py
- echo '{"jsonrpc":"2.0","method":"tools/list","id":1}' | python3 kalipentest_server.py


