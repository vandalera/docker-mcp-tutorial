# PowerShell script to configure Claude Desktop for the Kali Security MCP Server
param(
    [bool]$BackupExisting = $true
)

Write-Host "🔧 Configuring Claude Desktop for Kali Security MCP Server..." -ForegroundColor Cyan

# Define Claude Desktop config path
$claudeConfigPath = "$env:APPDATA\Claude\claude_desktop_config.json"
$claudeConfigDir = Split-Path $claudeConfigPath -Parent

# Create Claude config directory if it doesn't exist
if (!(Test-Path $claudeConfigDir)) {
    New-Item -ItemType Directory -Path $claudeConfigDir -Force | Out-Null
    Write-Host "📁 Created Claude config directory: $claudeConfigDir" -ForegroundColor Green
}

# Backup existing configuration if it exists
if (Test-Path $claudeConfigPath -and $BackupExisting) {
    $backupPath = "$claudeConfigPath.backup.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Copy-Item $claudeConfigPath $backupPath
    Write-Host "💾 Backed up existing configuration to: $backupPath" -ForegroundColor Yellow
}

# Create the MCP configuration
$mcpConfig = @{
    mcpServers = @{
        "kali-security" = @{
            command = "docker"
            args = @(
                "exec", "-i",
                "kali-security-mcp-server",
                "python", "/app/kali_security_server.py"
            )
        }
    }
}

# If config exists, merge with existing servers (except kali-security)
if (Test-Path $claudeConfigPath) {
    try {
        $existingConfig = Get-Content $claudeConfigPath -Raw | ConvertFrom-Json
        if ($existingConfig.mcpServers) {
            $existingConfig.mcpServers | Get-Member -MemberType NoteProperty | ForEach-Object {
                $serverName = $_.Name
                if ($serverName -ne "kali-security") {
                    $mcpConfig.mcpServers.$serverName = $existingConfig.mcpServers.$serverName
                }
            }
        }
    }
    catch {
        Write-Warning "Could not parse existing Claude config. Creating new configuration."
    }
}

# Write the configuration
$mcpConfig | ConvertTo-Json -Depth 10 | Set-Content $claudeConfigPath -Encoding UTF8

Write-Host "✅ Claude Desktop configuration updated successfully!" -ForegroundColor Green
Write-Host ""
Write-Host "Configuration written to: $claudeConfigPath" -ForegroundColor Gray
Write-Host ""
Write-Host "🚀 Next Steps:" -ForegroundColor Yellow
Write-Host "1. Restart Claude Desktop to load the new MCP server" -ForegroundColor White
Write-Host "2. Look for 'kali-security' tools in Claude Desktop" -ForegroundColor White
Write-Host "3. Try commands like:" -ForegroundColor White
Write-Host "   • 'Scan my test network 192.168.1.0/24 with nmap'" -ForegroundColor Gray
Write-Host "   • 'Run nikto scan on http://192.168.1.100'" -ForegroundColor Gray
Write-Host "   • 'Use dirb to find directories on http://192.168.1.100'" -ForegroundColor Gray
Write-Host "   • 'Search for Apache 2.4 exploits with searchsploit'" -ForegroundColor Gray
Write-Host ""
Write-Host "⚠️  Security Notice: Only scan networks you own or have permission to test!" -ForegroundColor Red