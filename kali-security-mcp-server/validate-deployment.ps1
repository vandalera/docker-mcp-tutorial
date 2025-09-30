#!/usr/bin/env powershell
# Final deployment validation and testing script

Write-Host "🛡️  Kali Linux Security MCP Server - Final Validation" -ForegroundColor Cyan
Write-Host "========================================================" -ForegroundColor Cyan

# Test Docker container status
Write-Host "`n1. 🐳 Checking Docker Container Status..." -ForegroundColor Yellow
$containerStatus = docker ps --filter "name=kali-security-mcp-server" --format "{{.Status}}"
if ($containerStatus -match "Up") {
    Write-Host "   ✅ Container is running: $containerStatus" -ForegroundColor Green
} else {
    Write-Host "   ❌ Container is not running" -ForegroundColor Red
    exit 1
}

# Test security tools
Write-Host "`n2. 🔧 Testing Security Tools..." -ForegroundColor Yellow
$tools = @(
    @{Name="nmap"; Command="nmap --version"}
    @{Name="nikto"; Command="nikto -Version"}
    @{Name="wpscan"; Command="wpscan --version"}
    @{Name="searchsploit"; Command="searchsploit --help"}
    @{Name="whatweb"; Command="whatweb --version"}
    @{Name="gobuster"; Command="gobuster version"}
)

foreach ($tool in $tools) {
    try {
        $result = docker exec kali-security-mcp-server sh -c $tool.Command 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "   ✅ $($tool.Name) - Available" -ForegroundColor Green
        } else {
            Write-Host "   ⚠️  $($tool.Name) - Warning: $result" -ForegroundColor Yellow
        }
    }
    catch {
        Write-Host "   ❌ $($tool.Name) - Error: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Test Claude Desktop configuration
Write-Host "`n3. ⚙️  Checking Claude Desktop Configuration..." -ForegroundColor Yellow
$claudeConfigPath = "$env:APPDATA\Claude\claude_desktop_config.json"
if (Test-Path $claudeConfigPath) {
    try {
        $config = Get-Content $claudeConfigPath -Raw | ConvertFrom-Json
        if ($config.mcpServers -and $config.mcpServers."kali-security") {
            Write-Host "   ✅ Claude Desktop MCP configuration found" -ForegroundColor Green
            Write-Host "   📁 Config location: $claudeConfigPath" -ForegroundColor Gray
        } else {
            Write-Host "   ⚠️  Claude Desktop config exists but no kali-security server found" -ForegroundColor Yellow
        }
    }
    catch {
        Write-Host "   ❌ Error parsing Claude Desktop configuration" -ForegroundColor Red
    }
} else {
    Write-Host "   ❌ Claude Desktop configuration not found" -ForegroundColor Red
}

# Test network connectivity
Write-Host "`n4. 🌐 Testing Network Connectivity..." -ForegroundColor Yellow
try {
    $testResult = docker exec kali-security-mcp-server nmap -sn 127.0.0.1 2>&1
    if ($testResult -match "Host is up") {
        Write-Host "   ✅ Network scanning capability confirmed" -ForegroundColor Green
    } else {
        Write-Host "   ⚠️  Network test completed with warnings" -ForegroundColor Yellow
    }
}
catch {
    Write-Host "   ❌ Network test failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Show example usage
Write-Host "`n🎯 Example Commands for Claude Desktop:" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "• 'Scan my local network 192.168.1.0/24 for open ports'" -ForegroundColor White
Write-Host "• 'Run a nikto vulnerability scan on http://192.168.1.100'" -ForegroundColor White  
Write-Host "• 'Use dirb to find hidden directories on http://192.168.1.100'" -ForegroundColor White
Write-Host "• 'Search for WordPress 6.3 exploits using searchsploit'" -ForegroundColor White
Write-Host "• 'Run whatweb to identify technologies on http://192.168.1.100'" -ForegroundColor White
Write-Host "• 'Use gobuster to brute force directories on http://192.168.1.100'" -ForegroundColor White

Write-Host "`n📋 Management Commands:" -ForegroundColor Cyan
Write-Host "======================" -ForegroundColor Cyan
Write-Host "• Stop container:    docker-compose down" -ForegroundColor Gray
Write-Host "• Start container:   docker-compose up -d" -ForegroundColor Gray
Write-Host "• View logs:         docker-compose logs -f" -ForegroundColor Gray
Write-Host "• Shell access:      docker exec -it kali-security-mcp-server bash" -ForegroundColor Gray

Write-Host "`n⚠️  IMPORTANT SECURITY NOTICE:" -ForegroundColor Red
Write-Host "=============================" -ForegroundColor Red
Write-Host "• Only scan networks you own or have explicit permission to test" -ForegroundColor Yellow
Write-Host "• This server restricts scans to private IP ranges (10.x.x.x, 172.16-31.x.x, 192.168.x.x)" -ForegroundColor Yellow
Write-Host "• Unauthorized network scanning is illegal in most jurisdictions" -ForegroundColor Yellow
Write-Host "• Always follow responsible disclosure practices" -ForegroundColor Yellow

Write-Host "`n✅ Deployment Complete! Restart Claude Desktop to access security tools." -ForegroundColor Green