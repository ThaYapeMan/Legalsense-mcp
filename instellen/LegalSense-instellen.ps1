# LegalSense-koppeling instellen voor Claude (Windows).
# Slaat de instellingen op in %USERPROFILE%\.legalsense\config.json.
# Token, wachtwoord en 2FA-geheim worden versleuteld met Windows (DPAPI):
# alleen jouw Windows-account op deze computer kan ze weer lezen.
$ErrorActionPreference = 'Stop'
$dir  = Join-Path $env:USERPROFILE '.legalsense'
$file = Join-Path $dir 'config.json'

function Lees([string]$vraag, [string]$standaard = '') {
  $p = if ($standaard) { "$vraag [$standaard]" } else { $vraag }
  $v = Read-Host $p
  if ([string]::IsNullOrWhiteSpace($v)) { $standaard } else { $v.Trim() }
}
function LeesGeheim([string]$vraag, [bool]$verplicht = $true) {
  while ($true) {
    $s = Read-Host $vraag -AsSecureString
    if ($s.Length -gt 0) { return (ConvertFrom-SecureString $s) }
    if (-not $verplicht) { return '' }
    Write-Host 'Dit veld is verplicht.' -ForegroundColor Yellow
  }
}

Write-Host ''
Write-Host 'LegalSense-koppeling voor Claude instellen' -ForegroundColor Cyan
Write-Host 'Wat je typt bij token, wachtwoord en 2FA-geheim blijft onzichtbaar.'
Write-Host ''
$cfg = [ordered]@{}
# De omgeving is het eerste deel van het adres, bijv. 'ambit' voor https://ambit.legalsense.nl.
do {
  $cfg.subdomain = Lees 'LegalSense-omgeving (bijv. ambit voor https://ambit.legalsense.nl)'
  if (-not $cfg.subdomain) { Write-Host 'Dit veld is verplicht.' -ForegroundColor Yellow }
} while (-not $cfg.subdomain)
$cfg.client_identifier_dpapi = LeesGeheim 'API client identifier'
$cfg.client_token_dpapi      = LeesGeheim 'API client token'
$cfg.username                = Lees 'Jouw LegalSense-gebruikersnaam'
$cfg.password_dpapi          = LeesGeheim 'Jouw LegalSense-wachtwoord'
$cfg.totp_secret_dpapi       = LeesGeheim '2FA-geheim (Enter = geen 2FA)' $false

New-Item -ItemType Directory -Force -Path $dir | Out-Null
$cfg | ConvertTo-Json | Set-Content -Path $file -Encoding UTF8
# Alleen de huidige gebruiker mag het bestand lezen.
icacls $file /inheritance:r /grant:r "$($env:USERNAME):(R,W)" | Out-Null

Write-Host ''
Write-Host "Opgeslagen in $file" -ForegroundColor Green
$node = Get-Command node -ErrorAction SilentlyContinue
if ($node) { Write-Host "Node.js gevonden: $(& node -v)" -ForegroundColor Green }
else { Write-Host 'Let op: Node.js is niet gevonden. Installeer de LTS-versie van https://nodejs.org en start Claude daarna opnieuw.' -ForegroundColor Yellow }
Write-Host 'Sluit Claude helemaal af (ook in het systeemvak) en start het opnieuw.'
Read-Host 'Druk op Enter om af te sluiten' | Out-Null
