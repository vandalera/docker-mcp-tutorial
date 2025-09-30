# Create directories for persistent storage
New-Item -ItemType Directory -Path "scan_results" -Force
New-Item -ItemType Directory -Path "wordlists" -Force

# Download common wordlists
Write-Host "📥 Downloading security wordlists..." -ForegroundColor Blue

$wordlists = @(
    @{ Name = "common.txt"; URL = "https://raw.githubusercontent.com/v0re/dirb/master/wordlists/common.txt" }
    @{ Name = "big.txt"; URL = "https://raw.githubusercontent.com/v0re/dirb/master/wordlists/big.txt" }
)

foreach ($wordlist in $wordlists) {
    $path = "wordlists\$($wordlist.Name)"
    if (!(Test-Path $path)) {
        try {
            Invoke-WebRequest -Uri $wordlist.URL -OutFile $path
            Write-Host "✅ Downloaded $($wordlist.Name)" -ForegroundColor Green
        }
        catch {
            Write-Host "⚠️  Failed to download $($wordlist.Name): $($_.Exception.Message)" -ForegroundColor Yellow
        }
    }
}

Write-Host "✅ Setup completed!" -ForegroundColor Green