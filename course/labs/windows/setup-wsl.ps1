<#
.SYNOPSIS
  Prepares a Windows 10/11 machine for the CAI course: WSL 2 + Ubuntu 24.04 + .wslconfig.

.USAGE
  Run in Windows PowerShell **as Administrator**:
    powershell -ExecutionPolicy Bypass -File .\course\labs\windows\setup-wsl.ps1

  Optional: -Distro Ubuntu-24.04  -MemoryGB 8  -Processors 4  -SkipWslConfig
#>
param(
    # 24.04 ships Python 3.12, which CAI targets. Newer Ubuntu also works: install_cai.sh
    # then fetches Python 3.12 with uv automatically.
    [string]$Distro = "Ubuntu-24.04",
    [int]$MemoryGB = 8,
    [int]$Processors = 4,
    [switch]$SkipWslConfig
)

$ErrorActionPreference = "Stop"

function Write-Step($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host "    [ok] $msg" -ForegroundColor Green }
function Write-Warn2($msg){ Write-Host "    [!]  $msg" -ForegroundColor Yellow }

# --- 1. Admin check ---------------------------------------------------------
Write-Step "Checking administrator rights"
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Please re-run this script from an *Administrator* PowerShell window." -ForegroundColor Red
    exit 1
}
Write-Ok "Running as Administrator"

# --- 2. Windows build -------------------------------------------------------
Write-Step "Checking Windows version"
$build = [int](Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion").CurrentBuildNumber
Write-Ok "Windows build $build"
if ($build -lt 19045) {
    Write-Warn2 "WSL 2 needs Windows 10 22H2 (build 19045) or newer. Please update Windows first."
}
$mirroredSupported = $build -ge 22621   # Windows 11 22H2+
if (-not $mirroredSupported) {
    Write-Warn2 "Mirrored networking needs Windows 11 22H2+. NAT mode will be used (see TROUBLESHOOTING.md)."
}

# --- 3. Virtualization ------------------------------------------------------
Write-Step "Checking CPU virtualization"
try {
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
    $hv  = (Get-CimInstance Win32_ComputerSystem).HypervisorPresent
    if ($hv -or $cpu.VirtualizationFirmwareEnabled) {
        Write-Ok "Virtualization is available"
    } else {
        Write-Warn2 "Virtualization looks disabled. Enable Intel VT-x / AMD-V (SVM) in BIOS/UEFI."
    }
} catch { Write-Warn2 "Could not query virtualization state; continuing." }

# --- 4. Install WSL + distro ------------------------------------------------
Write-Step "Installing / updating WSL"
$rebootNeeded = $false
wsl --status *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host "    Enabling WSL (this may take a few minutes)..."
    wsl --install --no-distribution
    $rebootNeeded = $true
} else {
    wsl --update
    Write-Ok "WSL present and updated"
}
wsl --set-default-version 2 *> $null

Write-Step "Installing $Distro"
$installed = (wsl -l -q) -replace "`0", "" | Where-Object { $_.Trim() -eq $Distro }
if ($installed) {
    Write-Ok "$Distro is already installed"
} else {
    wsl --install -d $Distro --no-launch
    if ($LASTEXITCODE -ne 0) { $rebootNeeded = $true }
    Write-Ok "$Distro install requested"
}

# --- 5. .wslconfig ----------------------------------------------------------
if (-not $SkipWslConfig) {
    Write-Step "Writing $env:USERPROFILE\.wslconfig"
    $cfgPath = Join-Path $env:USERPROFILE ".wslconfig"
    if (Test-Path $cfgPath) {
        Copy-Item $cfgPath "$cfgPath.bak" -Force
        Write-Warn2 "Existing .wslconfig backed up to .wslconfig.bak"
    }
    $lines = @("[wsl2]", "memory=${MemoryGB}GB", "processors=$Processors")
    if ($mirroredSupported) {
        $lines += "networkingMode=mirrored"
        $lines += "dnsTunneling=true"
        $lines += "autoProxy=true"
    }
    $lines | Set-Content -Path $cfgPath -Encoding ascii
    Write-Ok ".wslconfig written"
}

# --- 6. Next steps ----------------------------------------------------------
Write-Step "Done"
if ($rebootNeeded) {
    Write-Host "    REBOOT NOW, then open 'Ubuntu 24.04' from the Start menu and create your Linux user." -ForegroundColor Yellow
} else {
    Write-Host "    Run 'wsl --shutdown', then open 'Ubuntu 24.04' from the Start menu." -ForegroundColor Yellow
}
Write-Host @"

    Inside Ubuntu, continue with:
      cp -r /mnt/c/Users/$env:USERNAME/Desktop/Gear/cai/course ~/cai-course
      cd ~/cai-course && bash labs/scripts/install_cai.sh

"@
