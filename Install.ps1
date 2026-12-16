#requires -Version 5.1
[CmdletBinding()]
param([switch]$NoLaunch)

$ErrorActionPreference = 'Stop'
$uri = 'https://github.com/Yuan5520/CyClusters_Release/releases/download/v2.0.0-rc.2/CyClustersSetup.exe'
$expected = 'E0EEEB0373250C69611787AA3ACE05122CDE2AB8030B345194E9AC33DBB74028'
$path = Join-Path $env:TEMP ('CyClusters-' + [Guid]::NewGuid().ToString('N') + '.exe')
$previous = $ProgressPreference
try {
    if (-not [Environment]::Is64BitOperatingSystem) {
        throw 'CyClusters requires 64-bit Windows.'
    }
    $ProgressPreference = 'SilentlyContinue'
    Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $path -TimeoutSec 180
    if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $expected) {
        throw 'CyClusters Setup SHA256 mismatch. Installation stopped.'
    }
    $options = @{ FilePath = $path; PassThru = $true }
    if ($NoLaunch) { $options.ArgumentList = @('--no-launch') }
    $process = Start-Process @options
    $process.WaitForExit()
    if ($process.ExitCode -ne 0) { throw "CyClusters Setup failed ($($process.ExitCode))." }
    Write-Host 'CyClusters v2.0.0-rc.2 installed. Use a new PowerShell window for cyc --help.'
} finally {
    $ProgressPreference = $previous
    if (Test-Path -LiteralPath $path -PathType Leaf) { Remove-Item -LiteralPath $path -Force }
}
