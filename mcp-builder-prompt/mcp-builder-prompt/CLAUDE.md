Implementation Notes

- FastMCP initialization uses name only (no prompt parameter).
- All tool docstrings are single-line; parameters default to empty strings.
- No typing module generics used; all tools return strings.
- Logging configured to stderr via logging.basicConfig.
- Docker image based on kalilinux/kali-rolling; tools preinstalled.
- Process runs as non-root user mcpuser via USER instruction.
- Tini used as entrypoint for proper signal handling.

Environment Variables
- MAX_OUTPUT_BYTES: default 1048576
- DEFAULT_TIMEOUT: default 120

Adding Tools
1. Define function in kalipentest_server.py
2. Decorate with @mcp.tool()
3. Ensure single-line docstring and string defaults
4. Return a formatted string with clear success/error indicators

Safety
- Inputs sanitized minimally for target-like values; shell not used.
- Commands executed with subprocess.run(list) without shell.


