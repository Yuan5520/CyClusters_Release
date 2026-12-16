# 箫韶·编钟 Windows 客户端

**v2.0.0-rc.8 · 邀请试用版**　[下载安装包](https://github.com/Yuan5520/CyClusters_Release/releases/download/v2.0.0-rc.8/CyClustersSetup.exe)

使用 64 位 Windows 10 或 11。安装包自带运行环境，按当前 Windows 用户安装，含桌面应用和 `cyc` 命令行。已在 x64 设备上验证，ARM64 包待实机验证。连接集群需要管理员分配账号或邀请，并能访问相应站点。

## Windows 一行安装

先退出正在运行的编钟，按设备用途选**一条**命令，整行粘贴到 PowerShell。管理员发来的站点专用命令会自动填好站点。下方通用命令首次使用时需要你粘贴站点信息或完整邀请。

### 成员端和管理端

```powershell
& { $ErrorActionPreference='Stop'; if(-not [Environment]::Is64BitOperatingSystem){throw '64-bit Windows required'}; $d=Join-Path $env:LOCALAPPDATA 'CyClusters\Packages'; [void][IO.Directory]::CreateDirectory($d); $lock=[IO.File]::Open((Join-Path $d 'setup.lock'),'OpenOrCreate','ReadWrite','None'); try { $h='5EF7A0E3A71B954347CD7725DDA7C32CBF5E359DC964C63CF1ACD4490054D76B'; $src='https://github.com/Yuan5520/CyClusters_Release/releases/download/v2.0.0-rc.8/CyClustersSetup.exe'; $p=Join-Path $d 'CyClustersSetup.exe'; $part="$p.partial"; $marker="$p.sha256"; $prior="$p.previous"; $local=Join-Path (Get-Location).Path 'CyClustersSetup.exe'; function Test-CycPackage([string]$file){ return ((Test-Path -LiteralPath $file -PathType Leaf) -and ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -eq $h)) }; if(Test-CycPackage $local){$p=$local} elseif(-not (Test-CycPackage $p)) { if(!(Test-Path -LiteralPath $marker) -or [IO.File]::ReadAllText($marker) -ne $h){ if(Test-Path -LiteralPath $part){[IO.File]::Delete($part)}; [IO.File]::WriteAllText($marker,$h)}; if(-not (Test-CycPackage $part)){ $curl=Join-Path $env:SystemRoot 'System32\curl.exe'; if(!(Test-Path -LiteralPath $curl)){throw 'Download CyClustersSetup.exe from the release page to this folder, then run again.'}; & $curl -q -fsSL --proto '=https' --proto-redir '=https' --connect-timeout 12 --max-time 420 --speed-time 25 --speed-limit 1024 --continue-at - --output $part $src; if($LASTEXITCODE -ne 0){ if($LASTEXITCODE -in 33,36){[IO.File]::Delete($part)}; throw "Download interrupted ($LASTEXITCODE). Run this command again to resume, or save CyClustersSetup.exe in this folder."} }; if(-not (Test-CycPackage $part)){[IO.File]::Delete($part);throw 'SHA256 mismatch. Setup stopped.'}; if([IO.File]::Exists($p)){[IO.File]::Replace($part,$p,$prior)}else{[IO.File]::Move($part,$p)} }; $guard=[IO.File]::Open($p,'Open','Read','Read'); try { if((Get-FileHash -InputStream $guard -Algorithm SHA256).Hash -ne $h){throw 'SHA256 mismatch. Setup stopped.'}; $start=@{FilePath=$p;PassThru=$true};  $child=Start-Process @start; if(!$child.WaitForExit(120000)){throw 'Setup still running. Check its window before retrying.'}; if($child.ExitCode -ne 0){throw "Setup failed ($($child.ExitCode))"}; if([IO.File]::Exists($prior)){[IO.File]::Delete($prior)} } finally {$guard.Dispose()} } finally {$lock.Dispose()} }
```

仅提交任务、查看结果或管理集群，直接选这条。普通使用不需要 WSL、Tailscale 或本机管理员权限。

### 计算节点端

```powershell
& { $ErrorActionPreference='Stop'; if(-not [Environment]::Is64BitOperatingSystem){throw '64-bit Windows required'}; $d=Join-Path $env:LOCALAPPDATA 'CyClusters\Packages'; [void][IO.Directory]::CreateDirectory($d); $lock=[IO.File]::Open((Join-Path $d 'setup.lock'),'OpenOrCreate','ReadWrite','None'); try { $h='5EF7A0E3A71B954347CD7725DDA7C32CBF5E359DC964C63CF1ACD4490054D76B'; $src='https://github.com/Yuan5520/CyClusters_Release/releases/download/v2.0.0-rc.8/CyClustersSetup.exe'; $p=Join-Path $d 'CyClustersSetup.exe'; $part="$p.partial"; $marker="$p.sha256"; $prior="$p.previous"; $local=Join-Path (Get-Location).Path 'CyClustersSetup.exe'; function Test-CycPackage([string]$file){ return ((Test-Path -LiteralPath $file -PathType Leaf) -and ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -eq $h)) }; if(Test-CycPackage $local){$p=$local} elseif(-not (Test-CycPackage $p)) { if(!(Test-Path -LiteralPath $marker) -or [IO.File]::ReadAllText($marker) -ne $h){ if(Test-Path -LiteralPath $part){[IO.File]::Delete($part)}; [IO.File]::WriteAllText($marker,$h)}; if(-not (Test-CycPackage $part)){ $curl=Join-Path $env:SystemRoot 'System32\curl.exe'; if(!(Test-Path -LiteralPath $curl)){throw 'Download CyClustersSetup.exe from the release page to this folder, then run again.'}; & $curl -q -fsSL --proto '=https' --proto-redir '=https' --connect-timeout 12 --max-time 420 --speed-time 25 --speed-limit 1024 --continue-at - --output $part $src; if($LASTEXITCODE -ne 0){ if($LASTEXITCODE -in 33,36){[IO.File]::Delete($part)}; throw "Download interrupted ($LASTEXITCODE). Run this command again to resume, or save CyClustersSetup.exe in this folder."} }; if(-not (Test-CycPackage $part)){[IO.File]::Delete($part);throw 'SHA256 mismatch. Setup stopped.'}; if([IO.File]::Exists($p)){[IO.File]::Replace($part,$p,$prior)}else{[IO.File]::Move($part,$p)} }; $guard=[IO.File]::Open($p,'Open','Read','Read'); try { if((Get-FileHash -InputStream $guard -Algorithm SHA256).Hash -ne $h){throw 'SHA256 mismatch. Setup stopped.'}; $start=@{FilePath=$p;PassThru=$true}; $start.ArgumentList=@('--worker'); $child=Start-Process @start; if(!$child.WaitForExit(120000)){throw 'Setup still running. Check its window before retrying.'}; if($child.ExitCode -ne 0){throw "Setup failed ($($child.ExitCode))"}; if([IO.File]::Exists($prior)){[IO.File]::Delete($prior)} } finally {$guard.Dispose()} } finally {$lock.Dispose()} }
```

这条命令启动同一个应用的计算节点引导。机主先用成员账号登录，批准提交后才会检查计算环境。检测到已有算力登记会跳过，避免重复申请。首次安装 Ubuntu 可能要求系统授权、重启及首次启动，请在维护窗口完成，再点「复查」。参见 [Microsoft 的 WSL 安装说明](https://learn.microsoft.com/zh-cn/windows/wsl/install)。

计算节点由管理员接入站点内网并核验。默认只接机主自己的隔离 CPU 任务，经管理员单独核验为受管节点后才可接其他成员的隔离 CPU 任务。安装和登记均不会自行授予接单权限。请勿向其他人发送本机系统密码。

### 断线、离线和升级

- 下载中断时重跑原命令可续传，已验证的同版本缓存会直接复用。也可以将 [安装包](https://github.com/Yuan5520/CyClusters_Release/releases/download/v2.0.0-rc.8/CyClustersSetup.exe) 放在当前文件夹再运行同一条命令，适合不便访问 GitHub 的电脑。
- 命令核对固定版本的 SHA-256。校验失败会停止安装。当前安装包尚未进行代码签名。
- 已保存 [Install.ps1](Install.ps1) 且允许本地脚本时，可使用 `.\Install.ps1` 或 `.\Install.ps1 -Worker`。选项 `-NoLaunch` 只安装。另开 PowerShell 可运行 `cyc --help`。安装时无需关闭系统脚本策略。
- Ubuntu 24.04 原生节点可保存 [prepare-worker.sh](prepare-worker.sh)，校验摘要后使用 `sh prepare-worker.sh --check` 只读检查，或 `sh prepare-worker.sh --prepare` 补齐缺失组件。已配置 Slurm 或其他版本请联系管理员。成员客户端登录并获批后可用 `cyc device --compute yes` 申请。原生 Linux 节点仍需管理员完成内网、Slurm 和隔离执行核验。

## 第一次使用

1. **账号登录**适用于已有账号。首次连接时按提示粘贴管理员给出的站点信息，再输入用户名和密码。以后会记住站点，无需邀请码。
2. **邀请码注册**适用于首次开户。粘贴完整邀请，已连接站点则可填短邀请码。验证通过后按提示设置用户名与密码，创建成功自动登录。
3. 新电脑需要独立审批。把页面显示的设备编号告诉管理员，获批后页面会自动刷新。在公共电脑离开前请退出账号。
4. 点击「提交 3 条示例」试跑。完成后从传输记录打开结果目录，查看各任务的 `answer.json`。三组求和应为 55、5050、500500。
5. 在「发布任务」选择 Python 或 Shell 脚本，按需添加输入文件。程序在 Linux 环境执行，请把结果写入环境变量 `CYC_OUT` 指向的目录。断线后在传输记录查看重试，避免重复提交。
6. 换电脑可用原账号登录。新设备获批后，从「历史」找到自己的任务，在结果可用时点「取回结果」。自动接收优先回到原提交电脑。

## 电脑登记与管理

普通成员只看到本人任务、历史和用量。贡献算力是独立申请，需要管理员核验。已登记的计算机无需重复申请。登录会发送设备名称、系统及本站专用的硬件摘要，用于区分设备、识别已有节点。硬件原始编号保留在本机。

启用统一 HTTPS 接入的站点，管理员和成员使用同一条安装命令，可从不同网络登录，无需安装 Tailscale。新电脑首次使用仍需审批。管理员获批后可管理机器、会话、队列、用户和设备审批。公开仓库仅提供安装文件与说明。请勿在公开渠道发布邀请、站点连接信息、日志中的个人资料或任务文件。

### 管理操作

- 在「账户与设置 → 电脑」中，底部只保留等你决定的申请。已批准的电脑会移到上方，同一台电脑的多个授权会归到一起。选择账号可暂停提交、恢复或踢出该台电脑。踢出后，它再次登录需要重新审批。
- 在「账户与设置 → 用户管理 → 编辑」中，勾选「停用账号」再保存，可以临时关闭访问并保留设置。需要恢复时取消勾选并保存。曾批准的计算节点仍需管理员重新核验接单范围。
- 「删除用户」是单独的永久操作，须二次确认。它会注销所有设备并删除账号授权。历史任务和结果保留，共享项目由站点所有者接管，原用户名不能再次使用。有未结束任务的用户、自己和站点所有者受保护。

上传、下载、状态同步和重连各有预留连接。传输接近满载且链路健康时，客户端会在总上限内预建备用连接。空闲后会自动回收。某个方向连续超时或收到服务繁忙的响应时，该方向会逐步延长重试间隔，先用一个实际请求确认恢复。Windows 可同时接收 1 至 4 份结果，遇到失败会降低并发。客户端会压缩适合压缩的任务信息，列表未变化时只同步状态。传输中断后保留原请求编号，避免重复派发。若原提交电脑离线，站点可在直传重试后暂存结果，便于换机取回。

## 卸载与核验

在应用内退出账户，关闭窗口，再从 Windows 设置的「已安装的应用」中卸载编钟。已下载的结果、设备编号和待送任务保留。共享电脑应由管理员按本单位的资料管理流程清理。

`CyClustersSetup.exe` 的 SHA-256 为 `5ef7a0e3a71b954347cd7725dda7c32cbf5e359dc964c63cf1acd4490054d76b`。

`prepare-worker.sh` 的 SHA-256 为 `c9289532f9ddce0e3509b96c80ba836aa5477ca64d34c8349a6bf32ad5a15735`。
