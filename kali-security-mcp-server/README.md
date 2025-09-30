# Kali Linux Security MCP Server

A Model Context Protocol (MCP) server that provides penetration testing tools through Claude Desktop integration.

## 🛡️ Security Tools Included

- **nmap** - Network discovery and security auditing
- **nikto** - Web vulnerability scanner
- **dirb** - Directory and file brute force scanner
- **wpscan** - WordPress vulnerability scanner
- **searchsploit** - ExploitDB database search
- **whatweb** - Web technology identification
- **gobuster** - Directory brute force with improved performance

## 🚀 Quick Start

### Prerequisites

- Docker and Docker Compose installed
- Claude Desktop application
- Windows PowerShell or Linux/macOS terminal

### 1. Build and Run the Container

```powershell
# Navigate to the project directory
cd C:\Users\admin\Documents\docker-mcp-tutorial\kali-security-mcp-server

# Build the Docker image
docker-compose build

# Start the container
docker-compose up -d

# Check container status
docker-compose ps
```

### 2. Configure Claude Desktop

Create or update your Claude Desktop MCP configuration file:

**Windows**: `%APPDATA%\Claude\claude_desktop_config.json`
**macOS**: `~/Library/Application Support/Claude/claude_desktop_config.json`
**Linux**: `~/.config/Claude/claude_desktop_config.json`

Add this configuration:

```json
{
  "mcpServers": {
    "kali-security": {
      "command": "docker",
      "args": [
        "exec", "-i", 
        "kali-security-mcp-server",
        "python", "/app/kali_security_server.py"
      ]
    }
  }
}
```

### 3. Restart Claude Desktop

Close and restart Claude Desktop to load the new MCP server.

## 🔧 Usage Examples

Once configured, you can use these tools through Claude Desktop:

### Network Scanning
```
Scan my test network 192.168.1.0/24 for open ports
```

### Web Vulnerability Assessment
```
Run a nikto scan on http://192.168.1.100
```

### Directory Enumeration
```
Use dirb to find hidden directories on http://192.168.1.100
```

### WordPress Security Testing
```
Scan http://192.168.1.100/wordpress for vulnerabilities with wpscan
```

### Exploit Research
```
Search for Apache 2.4.41 exploits in the database
```

## 🛡️ Security Features

- **Network Restrictions**: Only allows scanning of private network ranges (10.x.x.x, 172.16-31.x.x, 192.168.x.x, 127.x.x.x)
- **Input Validation**: All inputs are validated and sanitized
- **Non-Root Execution**: Container runs as non-privileged user with minimal required capabilities
- **Timeout Limits**: All scans have timeout limits to prevent resource exhaustion
- **Container Isolation**: Runs in isolated Docker environment

## 📊 Available Tools

| Tool | Description | Example Usage |
|------|-------------|---------------|
| `nmap_scan` | Network discovery and port scanning | Basic, stealth, service, vulnerability scans |
| `nikto_scan` | Web server vulnerability assessment | HTTP/HTTPS vulnerability detection |
| `dirb_scan` | Directory and file enumeration | Hidden directory discovery |
| `wpscan` | WordPress security scanner | Plugin, theme, user enumeration |
| `searchsploit` | ExploitDB database search | Vulnerability research |
| `whatweb` | Web technology fingerprinting | CMS and framework identification |
| `gobuster_dir` | Fast directory brute force | High-performance directory discovery |

## 🔧 Advanced Configuration

### Custom Wordlists

Place custom wordlists in the `wordlists` directory:

```powershell
# Create wordlists directory
mkdir wordlists

# Add custom wordlist
copy my_custom_wordlist.txt wordlists/
```

### Persistent Scan Results

Results are saved in the `scan_results` volume and persist between container restarts.

### Environment Variables

Customize the server by setting environment variables in `docker-compose.yml`:

```yaml
environment:
  - PYTHONUNBUFFERED=1
  - LOG_LEVEL=INFO
  - SCAN_TIMEOUT=600
```

## 🐛 Troubleshooting

### Container Won't Start
```powershell
# Check container logs
docker-compose logs

# Check if ports are available
netstat -an | findstr :3001
```

### MCP Server Not Recognized in Claude
1. Verify Docker container is running: `docker-compose ps`
2. Check Claude Desktop config file syntax
3. Restart Claude Desktop application
4. Check Claude Desktop logs for MCP errors

### Permission Errors
```powershell
# Fix file permissions (if needed on Linux/macOS)
sudo chown -R 1000:1000 scan_results/
```

### Network Scanning Issues
- Ensure target is in private network range
- Check Windows Firewall settings
- Verify Docker network configuration

## 📝 Development

### Adding New Tools

1. Add tool binary to Dockerfile:
```dockerfile
RUN apt-get install -y new-security-tool
```

2. Add tool function to `kali_security_server.py`:
```python
@self.server.call_tool()
async def new_tool_scan(target: str) -> List[Dict[str, Any]]:
    # Implementation here
```

3. Add tool to list_tools() function

### Testing

```powershell
# Test individual tools
docker exec -it kali-security-mcp-server nmap -sn 192.168.1.1

# Test MCP server directly
docker exec -it kali-security-mcp-server python kali_security_server.py
```

## ⚖️ Legal Notice

This tool is for authorized security testing only. Users are responsible for:

- Obtaining proper authorization before scanning any networks
- Complying with applicable laws and regulations
- Using tools ethically and responsibly
- Respecting terms of service and privacy policies

**Unauthorized access to computer systems is illegal.**

## 📄 License

This project is provided as-is for educational and authorized security testing purposes.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new tools
4. Submit a pull request

## 📞 Support

For issues and questions:
1. Check the troubleshooting section
2. Review Docker and MCP documentation
3. Submit an issue with detailed logs and configuration