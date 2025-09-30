#!/usr/bin/env powershell
<#
.SYNOPSIS
    Deploy and configure Kali Linux Security MCP Server for Claude Desktop

.DESCRIPTION
    This script automates the complete setup process for the Kali Security MCP server,
    including Docker deployment, Claude Desktop configuration, and testing.

.EXAMPLE
    .\deploy-security-server.ps1
    
.NOTES
    Requires Docker Desktop and Claude Desktop to be installed
#>

param(
    [switch]$SkipBuild = $false,
    [switch]$TestOnly = $false,
    [string]$ClaudeConfigPath = ""
)

# Set error handling
$ErrorActionPreference = "Stop"

Write-Host "🛡️  Kali Linux Security MCP Server Deployment" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan

# Function to check if Docker is running
function Test-DockerRunning {
    try {
        docker version | Out-Null
        return $true
    }
    catch {
        return $false
    }
}

# Function to get Claude Desktop config path
function Get-ClaudeConfigPath {
    if ($ClaudeConfigPath) {
        return $ClaudeConfigPath
    }
    
    $configPath = "$env:APPDATA\Claude\claude_desktop_config.json"
    return $configPath
}

# Function to backup existing Claude config
function Backup-ClaudeConfig {
    param($configPath)
    
    if (Test-Path $configPath) {
        $backupPath = "$configPath.backup.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Copy-Item $configPath $backupPath
        Write-Host "✅ Backed up existing Claude config to: $backupPath" -ForegroundColor Green
    }
}

# Function to update Claude Desktop configuration
function Update-ClaudeConfig {
    param($configPath)
    
    $configDir = Split-Path $configPath -Parent
    if (!(Test-Path $configDir)) {
        New-Item -ItemType Directory -Path $configDir -Force | Out-Null
        Write-Host "📁 Created Claude config directory: $configDir" -ForegroundColor Yellow
    }
    
    # Create or update configuration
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
    
    # If config exists, merge with existing servers
    if (Test-Path $configPath) {
        try {
            $existingConfig = Get-Content $configPath -Raw | ConvertFrom-Json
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
    
    # Write updated configuration
    $mcpConfig | ConvertTo-Json -Depth 10 | Set-Content $configPath -Encoding UTF8
    Write-Host "✅ Updated Claude Desktop configuration" -ForegroundColor Green
}

# Function to test Docker setup
function Test-DockerSetup {
    Write-Host "🐳 Testing Docker setup..." -ForegroundColor Blue
    
    # Check if container exists and is running
    $containerStatus = docker ps -a --filter "name=kali-security-mcp-server" --format "{{.Status}}"
    
    if ($containerStatus -match "Up") {
        Write-Host "✅ Container is running" -ForegroundColor Green
        return $true
    }
    elseif ($containerStatus) {
        Write-Host "⚠️  Container exists but is not running" -ForegroundColor Yellow
        docker-compose up -d
        Start-Sleep 5
        return $true
    }
    else {
        Write-Host "❌ Container not found" -ForegroundColor Red
        return $false
    }
}

# Function to run security tool tests
function Test-SecurityTools {
    Write-Host "🔍 Testing security tools..." -ForegroundColor Blue
    
    $tests = @(
        @{ Tool = "nmap"; Command = "nmap --version" }
        @{ Tool = "nikto"; Command = "nikto -Version" }
        @{ Tool = "dirb"; Command = "dirb" }
        @{ Tool = "wpscan"; Command = "wpscan --version" }
        @{ Tool = "searchsploit"; Command = "searchsploit --help" }
        @{ Tool = "whatweb"; Command = "whatweb --version" }
        @{ Tool = "gobuster"; Command = "gobuster version" }
    )
    
    $results = @()
    
    foreach ($test in $tests) {
        try {
            $output = docker exec kali-security-mcp-server $test.Command.Split(' ')
            $results += @{ Tool = $test.Tool; Status = "✅ Available"; Output = $output[0] }
        }
        catch {
            $results += @{ Tool = $test.Tool; Status = "❌ Error"; Output = $_.Exception.Message }
        }
    }
    
    Write-Host "`nSecurity Tools Status:" -ForegroundColor Cyan
    $results | ForEach-Object {
        Write-Host "$($_.Status) $($_.Tool)" -ForegroundColor $(if ($_.Status -match "✅") { "Green" } else { "Red" })
    }
}

# Main deployment process
try {
    # Step 1: Check Docker
    Write-Host "`n🔍 Checking Docker installation..." -ForegroundColor Blue
    if (!(Test-DockerRunning)) {
        Write-Host "❌ Docker is not running. Please start Docker Desktop first." -ForegroundColor Red
        exit 1
    }
    Write-Host "✅ Docker is running" -ForegroundColor Green
    
    # Step 2: Build and deploy if not test-only
    if (!$TestOnly) {
        Write-Host "`n🏗️  Building and deploying container..." -ForegroundColor Blue
        
        if (!$SkipBuild) {
            Write-Host "Building Docker image..." -ForegroundColor Yellow
            docker-compose build
            if ($LASTEXITCODE -ne 0) {
                throw "Docker build failed"
            }
        }
        
        Write-Host "Starting container..." -ForegroundColor Yellow
        docker-compose up -d
        if ($LASTEXITCODE -ne 0) {
            throw "Container startup failed"
        }
        
        # Wait for container to be ready
        Write-Host "Waiting for container to be ready..." -ForegroundColor Yellow
        Start-Sleep 10
        
        Write-Host "✅ Container deployed successfully" -ForegroundColor Green
        
        # Step 3: Configure Claude Desktop
        Write-Host "`n⚙️  Configuring Claude Desktop..." -ForegroundColor Blue
        $claudeConfigPath = Get-ClaudeConfigPath
        
        # Backup existing config
        Backup-ClaudeConfig $claudeConfigPath
        
        # Update configuration
        Update-ClaudeConfig $claudeConfigPath
        
        Write-Host "📋 Claude Desktop configuration updated at: $claudeConfigPath" -ForegroundColor Green
    }
    
    # Step 4: Test deployment
    Write-Host "`n🧪 Testing deployment..." -ForegroundColor Blue
    
    if (!(Test-DockerSetup)) {
        throw "Docker setup test failed"
    }
    
    Test-SecurityTools
    
    # Step 5: Final instructions
    Write-Host "`n🎉 Deployment completed successfully!" -ForegroundColor Green
    Write-Host "================================================" -ForegroundColor Cyan
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "1. Restart Claude Desktop to load the new MCP server" -ForegroundColor White
    Write-Host "2. Open Claude Desktop and look for 'kali-security' in available tools" -ForegroundColor White
    Write-Host "3. Try commands like:" -ForegroundColor White
    Write-Host "   - 'Scan my test network 192.168.1.0/24'" -ForegroundColor Gray
    Write-Host "   - 'Run nikto scan on http://192.168.1.100'" -ForegroundColor Gray
    Write-Host "   - 'Search for Apache exploits'" -ForegroundColor Gray
    
    Write-Host "`nContainer management:" -ForegroundColor Yellow
    Write-Host "   Stop:    docker-compose down" -ForegroundColor Gray
    Write-Host "   Start:   docker-compose up -d" -ForegroundColor Gray
    Write-Host "   Logs:    docker-compose logs -f" -ForegroundColor Gray
    Write-Host "   Shell:   docker exec -it kali-security-mcp-server bash" -ForegroundColor Gray
    
    Write-Host "`n⚠️  Security Notice:" -ForegroundColor Red
    Write-Host "Only use these tools on networks you own or have explicit permission to test." -ForegroundColor Yellow
    
}
catch {
    Write-Host "`n❌ Deployment failed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Check the logs above for details." -ForegroundColor Yellow
    
    # Show container logs if they exist
    if (docker ps -a --filter "name=kali-security-mcp-server" --format "{{.Names}}" | Select-String "kali-security-mcp-server") {
        Write-Host "`n📋 Container logs:" -ForegroundColor Blue
        docker-compose logs --tail 20
    }
    
    exit 1
}