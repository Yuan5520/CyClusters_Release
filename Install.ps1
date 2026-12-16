#requires -Version 5.1
[CmdletBinding()]
param([switch]$Worker,[switch]$NoLaunch)

& {
$ErrorActionPreference='Stop';
if(-not [Environment]::Is64BitOperatingSystem){throw '64-bit Windows required'};
$d=Join-Path $env:LOCALAPPDATA 'CyClusters\Packages';
[void][IO.Directory]::CreateDirectory($d);
$lock=[IO.File]::Open((Join-Path $d 'setup.lock'),'OpenOrCreate','ReadWrite','None');
try {
$h='21F8B4D29E8570CD677E804D8450E609528A2562249B10C9D12213F654462AA1'; $src='https://github.com/Yuan5520/CyClusters_Release/releases/download/v2.0.0-rc.7/CyClustersSetup.exe';
$p=Join-Path $d 'CyClustersSetup.exe';
$part="$p.partial"; $marker="$p.sha256"; $prior="$p.previous";
$local=Join-Path (Get-Location).Path 'CyClustersSetup.exe';
function Test-CycPackage([string]$file){
return ((Test-Path -LiteralPath $file -PathType Leaf) -and ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -eq $h)) };
if(Test-CycPackage $local){$p=$local}
elseif(-not (Test-CycPackage $p)) {
if(!(Test-Path -LiteralPath $marker) -or [IO.File]::ReadAllText($marker) -ne $h){
if(Test-Path -LiteralPath $part){[IO.File]::Delete($part)};
[IO.File]::WriteAllText($marker,$h)};
if(-not (Test-CycPackage $part)){
$curl=Join-Path $env:SystemRoot 'System32\curl.exe';
if(!(Test-Path -LiteralPath $curl)){throw 'Download CyClustersSetup.exe from the release page to this folder, then run again.'};
& $curl -q -fsSL --proto '=https' --proto-redir '=https' --connect-timeout 12 --max-time 420 --speed-time 25 --speed-limit 1024 --continue-at - --output $part $src;
if($LASTEXITCODE -ne 0){
if($LASTEXITCODE -in 33,36){[IO.File]::Delete($part)};
throw "Download interrupted ($LASTEXITCODE). Run this command again to resume, or save CyClustersSetup.exe in this folder."} };
if(-not (Test-CycPackage $part)){[IO.File]::Delete($part);throw 'SHA256 mismatch. Setup stopped.'};
if([IO.File]::Exists($p)){[IO.File]::Replace($part,$p,$prior)}else{[IO.File]::Move($part,$p)} };
$guard=[IO.File]::Open($p,'Open','Read','Read');
try {
if((Get-FileHash -InputStream $guard -Algorithm SHA256).Hash -ne $h){throw 'SHA256 mismatch. Setup stopped.'};
$start=@{FilePath=$p;PassThru=$true};
if($NoLaunch){$start.ArgumentList=@('--no-launch')}elseif($Worker){$start.ArgumentList=@('--worker')};
$child=Start-Process @start;
if(!$child.WaitForExit(120000)){throw 'Setup still running. Check its window before retrying.'};
if($child.ExitCode -ne 0){throw "Setup failed ($($child.ExitCode))"};
if([IO.File]::Exists($prior)){[IO.File]::Delete($prior)}
} finally {$guard.Dispose()}
} finally {$lock.Dispose()}
}
